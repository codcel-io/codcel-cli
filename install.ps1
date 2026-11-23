# Installs the codcel CLI on Windows.
#
#   irm https://codcel.io/install.ps1 | iex
#
# Environment variables:
#   CODCEL_VERSION      version to install, e.g. 0.2.0 (default: latest release)
#   CODCEL_INSTALL_DIR  where to put codcel.exe (default: %LOCALAPPDATA%\Programs\codcel)
#   CODCEL_DOWNLOAD_BASE  mirror of the GitHub releases URL (requires CODCEL_VERSION),
#                       laid out as <base>/download/v<version>/<file>
#
# The download is verified against the release's SHA256SUMS before installing.
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"   # much faster Invoke-WebRequest on Windows PowerShell

$repo = "codcel-io/codcel-cli"
$base = if ($env:CODCEL_DOWNLOAD_BASE) { $env:CODCEL_DOWNLOAD_BASE.TrimEnd("/") } else { "https://github.com/$repo/releases" }
$target = "x86_64-pc-windows-msvc"   # also runs on Windows on Arm through emulation

$version = $env:CODCEL_VERSION
if ($version) { $version = $version.TrimStart("v") }
if (-not $version) {
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/latest" -Headers @{ "User-Agent" = "codcel-installer" }
    $version = $release.tag_name.TrimStart("v")
}

$dir = $env:CODCEL_INSTALL_DIR
if (-not $dir) { $dir = Join-Path $env:LOCALAPPDATA "Programs\codcel" }

$archive = "codcel-$version-$target.zip"
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("codcel-install-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    Write-Host "Installing codcel $version ($target) into $dir"
    Invoke-WebRequest -Uri "$base/download/v$version/$archive" -OutFile "$tmp\$archive" -UseBasicParsing
    Invoke-WebRequest -Uri "$base/download/v$version/SHA256SUMS" -OutFile "$tmp\SHA256SUMS" -UseBasicParsing

    $line = Get-Content "$tmp\SHA256SUMS" | Where-Object { ($_ -split '\s+')[1] -in @($archive, "*$archive") } | Select-Object -First 1
    if (-not $line) { throw "$archive is not listed in SHA256SUMS" }
    $expected = ($line -split '\s+')[0].ToLower()
    $actual = (Get-FileHash -Algorithm SHA256 "$tmp\$archive").Hash.ToLower()
    if ($expected -ne $actual) { throw "checksum mismatch for $archive (expected $expected, got $actual)" }

    Expand-Archive -Path "$tmp\$archive" -DestinationPath $tmp -Force
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Copy-Item "$tmp\codcel.exe" (Join-Path $dir "codcel.exe") -Force
} finally {
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}

& (Join-Path $dir "codcel.exe") --version

$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (-not (($userPath -split ';') -contains $dir)) {
    [Environment]::SetEnvironmentVariable("Path", (($userPath.TrimEnd(';'), $dir) -join ';').TrimStart(';'), "User")
    $env:Path = "$env:Path;$dir"
    Write-Host "Added $dir to your user PATH. Open a new terminal to use 'codcel'."
}
Write-Host "Done. Run 'codcel --help' to get started."
