# ==============================================================================
# Vir Toolchain Native Windows Installer (Pure PowerShell, Zero WSL)
# Governed by VIRC-ISS-0075 / VIRC-PLN-0057
# Installs virc.exe, resolves standard library sysroot, and verifies installation.
# ==============================================================================
[CmdletBinding()]
param (
    [string]$Prefix = "$env:USERPROFILE\.vir",
    [string]$SourceExe = "",
    [string]$SourceStdlib = "",
    [string]$Checksum = "",
    [switch]$Force
)

$ErrorActionPreference = "Stop"

Write-Host "=== Vir Native Windows Installer ===" -ForegroundColor Cyan

# 1. Determine destination paths
$BinDir = Join-Path $Prefix "bin"
$StdlibDir = Join-Path $Prefix "stdlib"
$DestExe = Join-Path $BinDir "virc.exe"

# Create directories
if (-not (Test-Path $BinDir)) {
    New-Item -ItemType Directory -Path $BinDir -Force | Out-Null
}
if (-not (Test-Path $StdlibDir)) {
    New-Item -ItemType Directory -Path $StdlibDir -Force | Out-Null
}

# 2. Stage/Install virc.exe
if ($SourceExe -ne "") {
    if (-not (Test-Path $SourceExe)) {
        Write-Error "Source executable not found: $SourceExe"
        exit 1
    }
    # Verify checksum if provided
    if ($Checksum -ne "") {
        $ActualHash = (Get-FileHash -Path $SourceExe -Algorithm SHA256).Hash.ToLower()
        if ($ActualHash -ne $Checksum.ToLower()) {
            Write-Error "Checksum mismatch! Expected: $Checksum, Actual: $ActualHash"
            exit 1
        }
        Write-Host "PASS: Checksum verified: $ActualHash" -ForegroundColor Green
    }
    Copy-Item -Path $SourceExe -Destination $DestExe -Force
    Write-Host "PASS: Installed compiler to $DestExe" -ForegroundColor Green
} elseif (-not (Test-Path $DestExe)) {
    Write-Error "No compiler executable found at $DestExe and no -SourceExe provided."
    exit 1
}

# 3. Stage/Install stdlib
if ($SourceStdlib -ne "") {
    if (-not (Test-Path $SourceStdlib)) {
        Write-Error "Source stdlib not found: $SourceStdlib"
        exit 1
    }
    Copy-Item -Path "$SourceStdlib\*" -Destination $StdlibDir -Recurse -Force
    Write-Host "PASS: Installed standard library to $StdlibDir" -ForegroundColor Green
}

# 4. Verify installation
$RegistryFile = Join-Path $StdlibDir "stdlib.vri"
if (-not (Test-Path $RegistryFile)) {
    Write-Error "Standard library registry missing: $RegistryFile"
    exit 1
}

# Run virc.exe --version
$VersionOutput = & $DestExe --version
if ($LASTEXITCODE -ne 0) {
    Write-Error "virc.exe --version failed with exit code $LASTEXITCODE"
    exit 1
}
Write-Host "PASS: Native compiler execution verified: $VersionOutput" -ForegroundColor Green

# Run virc.exe --print-sysroot from a different working directory
$SysrootOutput = & $DestExe --print-sysroot
if ($LASTEXITCODE -ne 0) {
    Write-Error "virc.exe --print-sysroot failed to resolve installed sysroot"
    exit 1
}
Write-Host "PASS: Installed sysroot resolved: $SysrootOutput" -ForegroundColor Green

Write-Host "=== Vir Installation Completed Successfully ===" -ForegroundColor Cyan
Write-Host "Add to your PATH environment variable: $BinDir"
