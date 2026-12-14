$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$env:VIR_SYSROOT = 'C:/Users/virtest/.vir'
$compiler = Join-Path $PSScriptRoot 'vir-audit-1112-compiler.exe'
Write-Output ('HOST=' + [Environment]::OSVersion.VersionString)
Write-Output ('CURRENT_BUILD_SHA256=' + (Get-FileHash $compiler -Algorithm SHA256).Hash)
Write-Output ('INSTALLED_SHA256=' + (Get-FileHash 'C:/Users/virtest/.vir/bin/virc.exe' -Algorithm SHA256).Hash)
& $compiler --version
foreach ($name in @('win_file_io_standalone', 'selectorAmbiguity', 'defaultScope')) {
    foreach ($level in 0..3) {
        $exe = "$name-O$level.exe"
        $build = Start-Process -FilePath $compiler -ArgumentList @("$name.vri", "-O$level", '--sysroot', $env:VIR_SYSROOT, '-o', $exe) -NoNewWindow -PassThru -Wait -RedirectStandardOutput "$name-O$level.compile.stdout.log" -RedirectStandardError "$name-O$level.compile.stderr.log"
        Write-Output ("$name O$level COMPILE_EXIT=" + $build.ExitCode)
        if ($build.ExitCode -eq 0) {
            $run = Start-Process -FilePath (Join-Path $PSScriptRoot $exe) -NoNewWindow -PassThru -Wait -RedirectStandardOutput "$name-O$level.run.stdout.log" -RedirectStandardError "$name-O$level.run.stderr.log"
            Write-Output ("$name O$level RUN_EXIT=" + $run.ExitCode)
            Get-Content "$name-O$level.run.stdout.log"
        }
    }
}
& ./vir-audit-1112-runner.exe --manifest manifest.tsv --fixtures . --virc $compiler --target windows-x86_64
Write-Output ("POSITIVE_RUNNER_EXIT=" + $LASTEXITCODE)
