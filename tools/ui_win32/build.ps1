$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$Src = Join-Path $RootDir "tools\ui_win32\vir_ui_win32.c"
$BinDir = Join-Path $RootDir "bin"
$Out = Join-Path $BinDir "vir_ui_win32.dll"

if (-not (Test-Path $BinDir)) {
    New-Item -ItemType Directory -Path $BinDir | Out-Null
}

if (Get-Command clang -ErrorAction SilentlyContinue) {
    & clang -O2 -Wall -Wextra -shared $Src -o $Out -luser32 -lgdi32 -limm32 -lcomdlg32 -ldwmapi
} elseif (Get-Command gcc -ErrorAction SilentlyContinue) {
    & gcc -O2 -Wall -Wextra -shared $Src -o $Out -luser32 -lgdi32 -limm32 -lcomdlg32 -ldwmapi
} elseif (Get-Command cl -ErrorAction SilentlyContinue) {
    & cl /nologo /O2 /W4 /LD $Src /Fe:$Out user32.lib gdi32.lib imm32.lib comdlg32.lib dwmapi.lib
} else {
    throw "No C compiler found (clang, gcc, or cl.exe required to build vir_ui_win32.dll)."
}

Write-Host "Built $Out"
