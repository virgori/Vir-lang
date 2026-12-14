$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root
foreach ($level in 0..3) {
    $name = "dispatch-failure-O$level"
    & (Join-Path $root "$name.exe") *> (Join-Path $root "$name.run.log")
    Write-Output "$name exit=$LASTEXITCODE"
}
$compiler = 'C:/Users/virtest/.vir/bin/virc.exe'
Get-FileHash -Algorithm SHA256 $compiler | Format-List
& $compiler --version *> (Join-Path $root 'native-compiler-version.log')
& $compiler (Join-Path $root 'win_file_io_standalone.vri') -o (Join-Path $root 'native-file-io.exe') *> (Join-Path $root 'native-file-io.compile.log')
$buildCode = $LASTEXITCODE
Write-Output "native file I/O compile=$buildCode"
if ($buildCode -eq 0) {
    & (Join-Path $root 'native-file-io.exe') *> (Join-Path $root 'native-file-io.run.log')
    Write-Output "native file I/O run=$LASTEXITCODE"
    Write-Output "native file exists=$(Test-Path (Join-Path $root 'win_native_io_test.txt'))"
}
exit 0
