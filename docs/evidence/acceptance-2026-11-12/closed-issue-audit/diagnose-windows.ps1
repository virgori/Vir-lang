$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$env:VIR_SYSROOT = 'C:/Users/virtest/.vir'
& ./vir-audit-1112-runner.exe --manifest manifest.tsv --fixtures . --virc ./vir-audit-1112-compiler.exe --target windows-x86_64 --verbose
Write-Output ("RELATIVE_COMPILER_RUNNER_EXIT=" + $LASTEXITCODE)
& ./vir-audit-1112-compiler.exe smoke.vri --target windows-x86_64 -o direct-smoke.exe
Write-Output ("DIRECT_SMOKE_COMPILE_EXIT=" + $LASTEXITCODE)
if (Test-Path ./direct-smoke.exe) {
    & ./direct-smoke.exe
    Write-Output ("DIRECT_SMOKE_RUN_EXIT=" + $LASTEXITCODE)
}
& ./vir-audit-1112-runner.exe --manifest manifest.tsv --fixtures . --virc C:/Users/virtest/.vir/bin/virc.exe --target windows-x86_64 --verbose
Write-Output ("INSTALLED_COMPILER_RUNNER_EXIT=" + $LASTEXITCODE)
