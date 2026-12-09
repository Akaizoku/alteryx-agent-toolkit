<#
.SYNOPSIS
    Compiles the zero-flash WindowsApplication launcher OpenInChrome.exe for the alteryx-chrome: protocol.
.DESCRIPTION
    Builds a tiny (~4-6 KB) C# WindowsApplication executable (no console subsystem = zero window flash)
    that handles alteryx-chrome:<path> URIs from Alteryx Designer Explorer Boxes:
      - Strips the alteryx-chrome: scheme, decodes URI escapes (%20), and normalizes to canonical Windows backslashes.
      - Opens .yxmd and .xlsx files via Windows Shell (UseShellExecute = true) so Designer activates existing tabs
        without opening duplicates and Excel opens workbooks directly.
      - Opens .html reports and directories in Google Chrome with --disable-features=AutofillAiWalletPrivatePasses.
.PARAMETER OutputPath
    Destination path for OpenInChrome.exe (defaults to .\OpenInChrome.exe alongside this script).
#>
[CmdletBinding()]
param(
    [string]$OutputPath = (Join-Path $PSScriptRoot "OpenInChrome.exe")
)

$ErrorActionPreference = "Stop"

$csharpSource = @'
using System;
using System.Diagnostics;
using System.IO;
using Microsoft.Win32;

internal static class Program
{
    private const string ChromeFlags = "--disable-features=AutofillAiWalletPrivatePasses";

    [STAThread]
    private static void Main(string[] args)
    {
        if (args == null || args.Length == 0)
        {
            return;
        }

        string raw = string.Join(" ", args).Trim().Trim('"');
        if (raw.StartsWith("alteryx-chrome:", StringComparison.OrdinalIgnoreCase))
        {
            raw = raw.Substring("alteryx-chrome:".Length);
        }

        raw = Uri.UnescapeDataString(raw).Trim();

        while (raw.StartsWith("/", StringComparison.Ordinal) && raw.Length > 2 && raw[2] == ':')
        {
            raw = raw.Substring(1);
        }

        string targetPath = raw.Replace('/', '\\');
        if (string.IsNullOrWhiteSpace(targetPath))
        {
            return;
        }

        try
        {
            targetPath = Path.GetFullPath(targetPath);
        }
        catch
        {
            // Keep normalized path if GetFullPath cannot parse it.
        }

        string ext = Path.GetExtension(targetPath).ToLowerInvariant();
        if (ext == ".yxmd" || ext == ".xlsx" || ext == ".xlsm" || ext == ".xls" || ext == ".csv")
        {
            LaunchWithShell(targetPath);
            return;
        }

        string chromePath = FindChromeExecutable();
        if (!string.IsNullOrEmpty(chromePath))
        {
            string argTarget = targetPath;
            if (File.Exists(targetPath) || Directory.Exists(targetPath))
            {
                argTarget = new Uri(targetPath).AbsoluteUri;
            }

            ProcessStartInfo psi = new ProcessStartInfo
            {
                FileName = chromePath,
                Arguments = ChromeFlags + " \"" + argTarget + "\"",
                UseShellExecute = false
            };
            Process.Start(psi);
            return;
        }

        LaunchWithShell(targetPath);
    }

    private static void LaunchWithShell(string path)
    {
        ProcessStartInfo psi = new ProcessStartInfo
        {
            FileName = path,
            UseShellExecute = true
        };
        Process.Start(psi);
    }

    private static string FindChromeExecutable()
    {
        string[] regKeys = new[]
        {
            @"SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe",
            @"SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe"
        };

        foreach (string keyPath in regKeys)
        {
            foreach (RegistryKey hive in new[] { Registry.CurrentUser, Registry.LocalMachine })
            {
                try
                {
                    using (RegistryKey key = hive.OpenSubKey(keyPath))
                    {
                        if (key != null)
                        {
                            string candidate = key.GetValue(null) as string;
                            if (!string.IsNullOrWhiteSpace(candidate) && File.Exists(candidate))
                            {
                                return candidate;
                            }
                        }
                    }
                }
                catch
                {
                    // Ignore inaccessible registry hives.
                }
            }
        }

        string[] defaultPaths = new[]
        {
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), @"Google\Chrome\Application\chrome.exe"),
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86), @"Google\Chrome\Application\chrome.exe"),
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), @"Google\Chrome\Application\chrome.exe")
        };

        foreach (string candidate in defaultPaths)
        {
            if (File.Exists(candidate))
            {
                return candidate;
            }
        }

        return null;
    }
}
'@

$outputDir = Split-Path -Parent $OutputPath
if ($outputDir -and -not (Test-Path -LiteralPath $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
}

Add-Type -TypeDefinition $csharpSource -OutputAssembly $OutputPath -OutputType WindowsApplication -ReferencedAssemblies "System.dll"

if (-not (Test-Path -LiteralPath $OutputPath)) {
    throw "Failed to compile OpenInChrome.exe at $OutputPath"
}

$fileInfo = Get-Item -LiteralPath $OutputPath
Write-Host ("Compiled {0} ({1:N1} KB)" -f $fileInfo.FullName, ($fileInfo.Length / 1KB)) -ForegroundColor Green
