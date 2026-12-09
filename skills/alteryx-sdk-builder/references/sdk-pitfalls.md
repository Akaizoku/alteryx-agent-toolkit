# Alteryx Platform SDK v2 — Critical Pitfalls & Fixes

Compact reference of the real-world AMP Engine, `SdkToolTestService`, `ayx_plugin_cli`, Designer sample path, and packaging pitfalls discovered when building and shipping Platform SDK v2 tools. Apply every guard below by default.

---

## 1. Deferred Outgoing Metadata Push in Connected Mode (Prevents `0xC0000005` Crash)

**Symptom**: `SdkEnginePlugin.dll` crashes with an Access Violation (`0xC0000005` / exit code `-1073741819`) during real AMP Engine execution when an optional input anchor is connected.

**Root Cause**: During `__init__`, `self.provider.incoming_anchors["Input"][conn]["metadata"]` may not decode to a `pyarrow.Schema`. If the tool falls back to pushing its standalone schema (e.g., 2 columns) in `__init__` and then writes a wider pass-through table (e.g., 4+ columns) in `on_record_batch`, AMP Engine crashes on the schema mismatch.

**Fix**: Track `self._metadata_pushed = False`. In connected mode, only push outgoing metadata in `__init__` if the incoming `pyarrow.Schema` actually decodes; otherwise defer `push_outgoing_metadata` until the first `on_record_batch`, build the exact pass-through schema from `batch.schema`, push once, and then call `write_to_anchor`:

```python
import pyarrow as pa


class MyTool(PluginV2):
    def __init__(self, provider: AMPProviderV2) -> None:
        self.provider = provider
        self.input_anchor = self.provider.incoming_anchors["Input"]
        self.has_input_connection: bool = len(self.input_anchor) > 0
        self._metadata_pushed: bool = False
        self._output_schema: pa.Schema | None = None

        if not self.has_input_connection:
            self._output_schema = self._build_standalone_schema()
            self.provider.push_outgoing_metadata("Output", self._output_schema)
            self._metadata_pushed = True
        else:
            incoming_schema = self._try_get_incoming_schema()
            if incoming_schema is not None:
                self._output_schema = self._build_passthrough_schema(incoming_schema)
                self.provider.push_outgoing_metadata("Output", self._output_schema)
                self._metadata_pushed = True

    def on_record_batch(self, batch: pa.Table, anchor: Anchor) -> None:
        if not self._metadata_pushed:
            self._output_schema = self._build_passthrough_schema(batch.schema)
            self.provider.push_outgoing_metadata("Output", self._output_schema)
            self._metadata_pushed = True
        # ... build result table matching self._output_schema ...
        self.provider.write_to_anchor("Output", result_table)
```

---

## 2. Defensive `AMPEnvironmentV2` Property Access

**Symptom**: Accessing `self.provider.environment.update_only` or `self.provider.environment.workflow_dir` raises `RuntimeError("Update Only has not been determined yet.")` (commonly inside `SdkToolTestService` or early lifecycle hooks).

**Fix**: Always wrap both properties in defensive helpers catching `(AttributeError, RuntimeError)`:

```python
def _is_update_only(provider: AMPProviderV2) -> bool:
    try:
        return bool(provider.environment.update_only)
    except (AttributeError, RuntimeError):
        return False


def _get_workflow_dir(provider: AMPProviderV2) -> str | None:
    try:
        wf_dir = provider.environment.workflow_dir
        return str(wf_dir) if wf_dir else None
    except (AttributeError, RuntimeError):
        return None
```

---

## 3. Portable Path Resolution & Sanitization

**Pitfalls**:
- Designer workflow dependency values arrive as either a plain `str` or a dict `{"#text": "..."}`.
- Users frequently paste Windows **Copy as path** strings wrapped in `"..."` or `'...'`.
- Naive URL regexes can accidentally flag Windows drive letters (`C:\...`).

**Fix**:
1. Normalize `{"#text": "..."}` → `str`, strip whitespace, and strip matching surrounding single/double quotes.
2. Reject URL schemes with a regex requiring `://` or `data:` so Windows drive letters pass cleanly:
   ```python
   import re

   _URL_SCHEME_RE = re.compile(r"^(?:[a-zA-Z][a-zA-Z0-9+.-]*://|data:)")
   ```
3. Resolve relative paths against `_get_workflow_dir(self.provider)` first, falling back to `os.getcwd()`.

---

## 4. `SdkToolTestService` Testing Caveats

1. **2-Argument `Anchor`**: `run_on_record_batch(batch, Anchor("Input", "1"))` requires an `ayx_python_sdk.core.constants.Anchor` instance with **2 arguments** (`name`, `connection`), not 3.
2. **Stream Overwrite on Every `run_*` Call**: Every `run_*` method on `SdkToolTestService` flushes and **overwrites** `plugin_service._data_streams`. Always assert `plugin_service._data_streams["Output"]` **immediately** after `run_on_record_batch`, before calling `run_on_incoming_connection_complete` or `run_on_complete`.

---

## 5. `backend/setup.py` `SUMMARY` `list[str]` Bug

The default `ayx_plugin_cli` template sets:

```python
SUMMARY = (__doc__ or "").split("\n")
```

and passes that `list[str]` to `setup(description=SUMMARY)`, which breaks modern `setuptools` metadata validation. Always change it to a single string:

```python
SUMMARY = (__doc__ or "").splitlines()[0]
```

---

## 6. Designer `Open Example` Relative Path Rule

Alteryx Designer resolves `<MetaInfo><Example><File>...</File></Example></MetaInfo>` inside `<ToolFolder>Config.xml` **relative to**:

```text
%APPDATA%\Alteryx\Samples\<lang>\02 Learn_one_tool_at_a_time\
```

Placing a sample under `Samples\<lang>\Tools\` causes the tool palette's **Open Example** hyperlink to silently fail.

**Correct layout**:
- File location: `Samples\en\02 Learn_one_tool_at_a_time\<CategoryName>\<ToolName> Example Workflow.yxmd`
- `<Example><File>` value: `<CategoryName>\<ToolName> Example Workflow.yxmd`
- Sample dataset reference inside the `.yxmd`: `..\..\..\data\<ToolName>\<file>` with `isWorkflowDependency="True"`.

---

## 7. `ayx_plugin_cli` Cache Hygiene & Spaces in Workspace Paths

1. **Spaces in Workspace Path (`ayx_plugin_cli 1.4.0`)**: `ayx_plugin_cli` invokes Python subprocesses with unquoted paths. When the repository path contains spaces, map a temporary drive with `subst <Letter>: "<Root>"` (auto-selecting a free letter `Z..D`), run `ayx_plugin_cli` from `<Letter>:\`, and clean up with `subst <Letter>: /D` in a `finally` block.
2. **Stale Local Package Cache**: `ayx_plugin_cli`'s `doit` task tracks `requirements-local.txt` mtime, **not** `backend/ayx_plugins/*.py`. Always delete `.ayx_cli.cache\dist\ayx_plugins*` before `create-yxi` so local code edits are never skipped.
3. **Windows `WinError 5` (`PermissionError`)**: When `requirements-thirdparty.txt` is newer than `.ayx_cli.cache\dist\ayx_python_sdk\__init__.py`, `pip install --target --upgrade` can fail with `WinError 5` on existing `__pycache__` directories. Wipe `.ayx_cli.cache\dist` whenever `requirements-thirdparty.txt` is newer.

---

## 8. Anchored `^Resources(/|$)` Leak-Check Regex

When verifying a built `.yxi` archive for leaked repository files, **always anchor** `^Resources(/|$)` to the archive root. An unanchored `Resources` regex matches `ayx_python_sdk/providers/amp_provider/resources/` inside `site-packages` and triggers false-positive test failures.

---

## 9. Safe `site-packages` Pruning Rules

Pruning cuts `.yxi` archive size dramatically (typically 40–50% smaller and >60% fewer files) without breaking runtime imports:

| Safe to Remove | Never Remove |
| :--- | :--- |
| All `__pycache__/` directories and `*.pyc` / `*.pyo` files | `.dll` and `.pyd` runtime binaries |
| `ayx_python_sdk/docs/` (Sphinx `.doctrees`, ~30+ MB) | `*.dist-info/METADATA` (required by `importlib.metadata`) |
| Unused `site-packages/bin/` CLI executables (e.g., `magika.exe`) | Package data/model weights required at runtime |
| Third-party `tests/` and `benchmarks/` directories (excluding `ayx_plugins`) | `ayx_plugins/` modules |
| C/C++ build headers & static libs (`include/`, `*.lib`, `*.a`, `*.h`, `*.hpp`, `*.c`, `*.cpp`, `*.pyx`, `*.pxd`) | `ayx_python_sdk/providers/amp_provider/resources/` |

Always run the `AlteryxEngineCmd.exe` end-to-end verification gate against the **pruned** `.yxi` to confirm zero runtime regressions.
