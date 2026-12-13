Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$repoRoot = Split-Path -Parent $PSScriptRoot

$moduleFiles = @(
  'action.sh',
  'armed',
  'control.sh',
  'customize.sh',
  'disable',
  'float-bits.tsv',
  'float-overlay.jar',
  'module.prop',
  'radius.dm',
  'README-KO.md',
  'README.md',
  'service.sh',
  'skip_mount',
  'uninstall.sh',
  'webroot/app.js',
  'webroot/index.html'
)

$binaryFiles = @('float-overlay.jar')

function Assert-TextHygiene {
  param(
    [Parameter(Mandatory = $true)][string]$FullPath,
    [Parameter(Mandatory = $true)][string]$RelativePath
  )
  $bytes = [System.IO.File]::ReadAllBytes($FullPath)
  if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
    throw "UTF-8 BOM detected in text file: $RelativePath"
  }
  if ($bytes -contains 0x0D) {
    throw "CRLF/CR byte (0x0D) detected in text file: $RelativePath"
  }
}

function Get-Sha256Hex {
  param([Parameter(Mandatory = $true)][string]$FullPath)
  return (Get-FileHash -LiteralPath $FullPath -Algorithm SHA256).Hash.ToLowerInvariant()
}

# 1. Verify all 16 module files + SHA256SUMS.json exist and satisfy LF / UTF-8 no-BOM rules.
foreach ($rel in $moduleFiles) {
  $full = Join-Path $repoRoot ($rel -replace '/', '\')
  if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
    throw "Missing required module file: $rel"
  }
  if ($binaryFiles -notcontains $rel) {
    Assert-TextHygiene -FullPath $full -RelativePath $rel
  }
}

$sumsPath = Join-Path $repoRoot 'SHA256SUMS.json'
if (-not (Test-Path -LiteralPath $sumsPath -PathType Leaf)) {
  throw 'Missing SHA256SUMS.json'
}
Assert-TextHygiene -FullPath $sumsPath -RelativePath 'SHA256SUMS.json'

# 2. Verify SHA256SUMS.json contains exactly the 16 module files and every digest matches disk bytes.
$sumsRaw = [System.IO.File]::ReadAllText($sumsPath, [System.Text.UTF8Encoding]::new($false))
$sumsObj = $sumsRaw | ConvertFrom-Json
$sumProps = @($sumsObj.PSObject.Properties | ForEach-Object { $_.Name })

if ($sumProps.Count -ne $moduleFiles.Count) {
  throw "SHA256SUMS.json entry count mismatch: expected $($moduleFiles.Count), got $($sumProps.Count)"
}

foreach ($key in $sumProps) {
  if ($moduleFiles -notcontains $key) {
    throw "Unexpected entry in SHA256SUMS.json: $key"
  }
}

Write-Host 'Verifying SHA256SUMS.json (16 module files)...'
foreach ($rel in $moduleFiles) {
  $prop = $sumsObj.PSObject.Properties[$rel]
  if ($null -eq $prop) {
    throw "Missing entry in SHA256SUMS.json: $rel"
  }
  $expected = [string]$prop.Value
  if ($expected -cnotmatch '^[0-9a-f]{64}$') {
    throw "Invalid lowercase SHA-256 format in SHA256SUMS.json for ${rel}: $expected"
  }
  $full = Join-Path $repoRoot ($rel -replace '/', '\')
  $actual = Get-Sha256Hex -FullPath $full
  if ($actual -cne $expected) {
    throw "SHA-256 mismatch for ${rel}: expected $expected, actual $actual"
  }
  Write-Host ("  OK  {0,-20} {1}" -f $rel, $actual)
}

# 3. Read version from module.prop.
$modulePropPath = Join-Path $repoRoot 'module.prop'
$modulePropLines = [System.IO.File]::ReadAllLines($modulePropPath, [System.Text.UTF8Encoding]::new($false))
$versionLine = $modulePropLines | Where-Object { $_ -match '^version=(.+)$' } | Select-Object -First 1
if (-not $versionLine) {
  throw 'Could not read version= from module.prop'
}
$version = ($versionLine -replace '^version=', '').Trim()

# 4. Package 17 entries (16 module files + SHA256SUMS.json) with strict POSIX '/' entry paths.
$distDir = Join-Path $repoRoot 'dist'
if (-not (Test-Path -LiteralPath $distDir -PathType Container)) {
  [void](New-Item -ItemType Directory -Path $distDir)
}

$zipName = "galaxyXR-boundary-radius-v$version.zip"
$zipPath = Join-Path $distDir $zipName
if (Test-Path -LiteralPath $zipPath) {
  Remove-Item -LiteralPath $zipPath -Force
}

$packageEntries = @($moduleFiles) + @('SHA256SUMS.json')

$zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
try {
  foreach ($rel in $packageEntries) {
    $entryName = $rel -replace '\\', '/'
    $full = Join-Path $repoRoot ($rel -replace '/', '\')
    [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
      $zip,
      $full,
      $entryName,
      [System.IO.Compression.CompressionLevel]::Optimal
    )
  }
}
finally {
  $zip.Dispose()
}

# 5. Re-open ZIP to verify exact 17 entries and strictly POSIX '/' separators.
$verifyZip = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
try {
  $entries = @($verifyZip.Entries | ForEach-Object { $_.FullName })
  if ($entries.Count -ne 17) {
    throw "ZIP entry count mismatch: expected 17, got $($entries.Count)"
  }
  foreach ($name in $entries) {
    if ($name.Contains('\')) {
      throw "Backslash detected in ZIP entry path: $name"
    }
  }
  Write-Host ''
  Write-Host ("Built release ZIP: {0} ({1} entries)" -f $zipPath, $entries.Count)
  foreach ($e in $verifyZip.Entries) {
    Write-Host ("  ZIP {0,-22} {1,6} bytes" -f $e.FullName, $e.Length)
  }
}
finally {
  $verifyZip.Dispose()
}

$zipSha = Get-Sha256Hex -FullPath $zipPath
Write-Host ("ZIP SHA-256: {0}" -f $zipSha)
