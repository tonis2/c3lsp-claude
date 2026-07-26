# Install the C3 language server (github.com/tonis2/lsp) onto your PATH as `c3-lsp`.
# Native Windows counterpart of install.sh.
#
#   powershell -ExecutionPolicy Bypass -File install.ps1
#   powershell -ExecutionPolicy Bypass -File install.ps1 -Version v0.2.2
#   powershell -ExecutionPolicy Bypass -File install.ps1 -InstallDir C:\tools\bin
#
param(
    [string]$InstallDir = (Join-Path $env:USERPROFILE '.local\bin'),
    [string]$Version = 'latest'
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$repo = 'tonis2/lsp'
# Windows releases are x86_64-only; ARM Windows runs them through x64 emulation.
$asset = 'c3-lsp-windows-x86_64.zip'

if ($Version -eq 'latest') {
    $api = "https://api.github.com/repos/$repo/releases/latest"
} else {
    $api = "https://api.github.com/repos/$repo/releases/tags/$Version"
}

Write-Host "Looking up $asset ($Version) ..."
$release = Invoke-RestMethod -Uri $api
$url = ($release.assets | Where-Object { $_.name -eq $asset }).browser_download_url
if (-not $url) {
    throw "no release asset matching '$asset' found at $api; available assets are listed at https://github.com/$repo/releases"
}

$tmp = Join-Path ([IO.Path]::GetTempPath()) ('c3lsp-' + [IO.Path]::GetRandomFileName())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    Write-Host "Downloading $url"
    $zip = Join-Path $tmp 'c3lsp.zip'
    Invoke-WebRequest -Uri $url -OutFile $zip
    Expand-Archive -Path $zip -DestinationPath $tmp

    # The release archive ships the binary as `lsp.exe`; Claude Code invokes it as `c3-lsp`.
    $bin = Get-ChildItem -Path $tmp -Recurse -File |
        Where-Object { $_.Name -in 'lsp.exe', 'c3-lsp.exe' } |
        Select-Object -First 1
    if (-not $bin) { throw 'no server binary found inside the archive' }

    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
    Copy-Item $bin.FullName (Join-Path $InstallDir 'c3-lsp.exe') -Force
} finally {
    Remove-Item -Recurse -Force $tmp
}

$installed = Join-Path $InstallDir 'c3-lsp.exe'
Write-Host "Installed: $installed ($(& $installed --version 2>$null))"

# Claude Code launches the server by bare name, so $InstallDir must be on PATH.
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (($userPath -split ';') -notcontains $InstallDir) {
    [Environment]::SetEnvironmentVariable('Path', "$userPath;$InstallDir", 'User')
    $env:Path = "$env:Path;$InstallDir"
    Write-Host ""
    Write-Host "Added $InstallDir to your user PATH."
    Write-Host "Restart your terminal (and Claude Code) so the change takes effect."
}
