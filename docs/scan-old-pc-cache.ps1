<#
.SYNOPSIS
    Read-only forensic scanner for 2013-2015 Windows PC backups and old hard drives.
    Searches for cached Zynga Ninja Kingdom / Dojo Mojo ("ninjaclans") Flash files,
    browser cache entries (ASCII/UTF-8 and UTF-16LE), and Charles/Fiddler captures.

.DESCRIPTION
    - 100% read-only: never modifies, deletes, or uploads any file.
    - Uses -Force so Hidden and System folders (AppData, Temporary Internet Files,
      Content.IE5, INetCache, Macromedia) are never skipped.
    - Scans both UTF-8/ASCII and UTF-16LE byte patterns (catches Chrome blockfiles,
      Firefox cache2, IE Content.IE5 / index.dat / WebCacheV01.dat, Flash AssetCache
      and #SharedObjects, Opera, Yandex, Safari, Pale Moon, and Waterfox).

.EXAMPLE
    .\scan-old-pc-cache.ps1 -RootPath "E:\Users"
.EXAMPLE
    .\scan-old-pc-cache.ps1 -RootPath "E:\Users" -MaxFileSizeMB 512
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$RootPath,

    [int]$MaxFileSizeMB = 512
)

$ErrorActionPreference = 'SilentlyContinue'

if (-not (Test-Path -LiteralPath $RootPath)) {
    Write-Host "ERROR: Path not found: $RootPath" -ForegroundColor Red
    exit 1
}

$keywords = @(
    'ninjaclans',
    'fb.ninjaclans.zynga.com',
    'akamaihd.net/ninjaclans',
    'Game.7001153',
    'Game.2001153',
    '550934211623626',
    '5000972',
    'pvev2_world1',
    'removeDefenderToriiGate',
    'jadeMineDestroyed',
    'ninjakingdom',
    'dojomojo'
)

# Pre-build both ASCII/UTF-8 and UTF-16LE byte patterns (case-insensitive via lowercasing bytes)
$asciiPatterns = @()
$utf16Patterns = @()
foreach ($kw in $keywords) {
    $low = $kw.ToLowerInvariant()
    $asciiPatterns += [PSCustomObject]@{ Label = $kw; Bytes = [Text.Encoding]::ASCII.GetBytes($low) }
    $utf16Patterns += [PSCustomObject]@{ Label = "$kw (UTF-16LE)"; Bytes = [Text.Encoding]::Unicode.GetBytes($low) }
}

# Fast C# chunked binary scanner (avoids loading huge files into RAM and handles NUL bytes)
Add-Type -TypeDefinition @"
using System;
using System.IO;
using System.Collections.Generic;

public static class NkBinaryScanner {
    private static bool MatchAt(byte[] buf, int len, int pos, byte[] pat) {
        if (pos + pat.Length > len) return false;
        for (int j = 0; j < pat.Length; j++) {
            byte b = buf[pos + j];
            if (b >= 65 && b <= 90) b = (byte)(b + 32); // ASCII A-Z -> a-z
            if (b != pat[j]) return false;
        }
        return true;
    }

    public static string ScanFile(string path, byte[][] patterns, string[] labels) {
        const int chunkSize = 2 * 1024 * 1024; // 2 MB chunks
        const int overlap = 128;
        byte[] buf = new byte[chunkSize + overlap];
        try {
            using (FileStream fs = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete)) {
                int carry = 0;
                while (true) {
                    int read = fs.Read(buf, carry, chunkSize);
                    if (read <= 0) break;
                    int total = carry + read;
                    for (int p = 0; p < patterns.Length; p++) {
                        byte[] pat = patterns[p];
                        byte first = pat[0];
                        int limit = total - pat.Length;
                        for (int i = 0; i <= limit; i++) {
                            byte b = buf[i];
                            if (b >= 65 && b <= 90) b = (byte)(b + 32);
                            if (b == first && MatchAt(buf, total, i, pat)) {
                                return labels[p];
                            }
                        }
                    }
                    if (total > overlap) {
                        Buffer.BlockCopy(buf, total - overlap, buf, 0, overlap);
                        carry = overlap;
                    } else {
                        carry = total;
                    }
                }
            }
        } catch {
            return null;
        }
        return null;
    }
}
"@ -Language CSharp

$allPatBytes = @()
$allPatLabels = @()
foreach ($p in ($asciiPatterns + $utf16Patterns)) {
    $allPatBytes += ,$p.Bytes
    $allPatLabels += $p.Label
}
[byte[][]]$patArray = $allPatBytes
[string[]]$lblArray = $allPatLabels

$maxBytes = [int64]$MaxFileSizeMB * 1MB

Write-Host "=== Ninja Kingdom / ninjaclans Read-Only Cache Scanner ===" -ForegroundColor Cyan
Write-Host "Target: $RootPath (Hidden & System folders included; max file: ${MaxFileSizeMB} MB)" -ForegroundColor Gray

# 1. Filename scan across entire tree (including Hidden & System files via -Force)
Write-Host "`n[1/2] Checking filenames (SWF, XML, captures, codename hits)..." -ForegroundColor Yellow
$nameRegex = '(?i)(ninjaclan|dojomojo|ninjakingdom|7001153|2001153|550934211623626|5000972|Game\.\d+(?:\[\d+\])?\.swf|\.(chls|saz|har)$)'
$nameHits = @(Get-ChildItem -LiteralPath $RootPath -Recurse -File -Force | Where-Object {
    $_.FullName -match $nameRegex
})
foreach ($f in $nameHits) {
    Write-Host "  FILENAME HIT: $($f.FullName) ($($f.Length) bytes, $($f.LastWriteTime.ToString('yyyy-MM-dd')))" -ForegroundColor Green
}

# 2. Browser & Flash cache content scan (including Hidden & System folders via -Force)
Write-Host "`n[2/2] Scanning browser & Flash cache folders (ASCII/UTF-8 + UTF-16LE)..." -ForegroundColor Yellow
$cacheDirRegex = '(?i)(Chrome\\User Data|Chromium\\User Data|YandexBrowser\\User Data|Dragon\\User Data|Torch\\User Data|Opera Software|Opera\\cache|Firefox\\Profiles|Pale Moon\\Profiles|Waterfox\\Profiles|Temporary Internet Files|Content\.IE5|INetCache|Windows\\WebCache|Macromedia\\Flash Player|Adobe\\Flash Player\\AssetCache|Pepper Data|\\cache2$|\\Cache_Data$|\\Cache$)'

$allCandDirs = @(Get-ChildItem -LiteralPath $RootPath -Recurse -Directory -Force | Where-Object {
    $_.FullName -match $cacheDirRegex
})

# Deduplicate nested matches so we don't scan the same subfolder twice
$sortedDirs = $allCandDirs | Sort-Object { $_.FullName.Length }
$rootCacheDirs = @()
foreach ($d in $sortedDirs) {
    $isChild = $false
    foreach ($parent in $rootCacheDirs) {
        if ($d.FullName.StartsWith($parent.FullName + '\', [StringComparison]::OrdinalIgnoreCase)) {
            $isChild = $true
            break
        }
    }
    if (-not $isChild) { $rootCacheDirs += $d }
}

Write-Host "  Found $($rootCacheDirs.Count) top-level browser/Flash cache directories."

$contentHits = 0
$chromeBlockHit = $false
$scannedFiles = 0

foreach ($dir in $rootCacheDirs) {
    $files = Get-ChildItem -LiteralPath $dir.FullName -Recurse -File -Force | Where-Object {
        $_.Length -gt 0 -and $_.Length -le $maxBytes
    }
    foreach ($f in $files) {
        $scannedFiles++
        $hit = [NkBinaryScanner]::ScanFile($f.FullName, $patArray, $lblArray)
        if ($hit) {
            $contentHits++
            Write-Host "  CACHE HIT: $($f.FullName) ($($f.Length) bytes) -> [$hit]" -ForegroundColor Green
            if ($f.Name -match '^data_[0-3]$|^index$') { $chromeBlockHit = $true }
        }
    }
}

Write-Host "`n=== Scan Complete ===" -ForegroundColor Cyan
Write-Host "Files scanned in cache dirs : $scannedFiles"
Write-Host "Filename hits               : $($nameHits.Count)"
Write-Host "Cache content hits          : $contentHits"

if ($chromeBlockHit) {
    Write-Host "`nIMPORTANT: A Chrome blockfile (data_0..3 / index) matched!" -ForegroundColor Yellow
    Write-Host "Keep the ENTIRE Cache folder intact (including index, data_0..3, and all f_* files)." -ForegroundColor Yellow
    Write-Host "Chrome stores URLs in data_* and compressed .swf payloads in adjacent f_* files." -ForegroundColor Yellow
}
