$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = 'C:/Users/virtest/AppData/Local/Temp/vir-run-tests-20261106-78424f2d'
$repo = $root + '/repo'

function Get-VerifiedArchive {
    param([string]$Url, [string]$Path, [string]$Hash)
    Invoke-WebRequest -UseBasicParsing -Uri $Url -OutFile $Path
    $actual = (Get-FileHash $Path -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -ne $Hash) { throw ('Checksum mismatch: ' + $Path) }
    Write-Output ('VERIFIED ' + $Path + ' ' + $actual)
}

Get-VerifiedArchive 'https://www.python.org/ftp/python/3.14.10/python-3.14.10-embed-amd64.zip' ($root + '/python.zip') '90905e64a840557d8c1bc4f5b74db3d7ee85e3ffb217611cac1c7813acea4159'
Expand-Archive -Path ($root + '/python.zip') -DestinationPath ($root + '/python')
Copy-Item ($root + '/python/python.exe') ($root + '/python/python3.exe')
Get-VerifiedArchive 'https://nodejs.org/dist/v24.22.2/node-v24.22.2-win-x64.zip' ($root + '/node.zip') 'ca1bff5d8ead13c9f2ea404a176db46bd430704d5b5113734049fa365e7799e2'
Expand-Archive -Path ($root + '/node.zip') -DestinationPath ($root + '/node')
New-Item -ItemType Directory -Force -Path ($repo + '/bin') | Out-Null
Copy-Item 'C:/Users/virtest/.vir/bin/virc.exe' ($repo + '/bin/virc.exe')

$env:PATH = $root + '/python;' + $root + '/node/node-v24.22.2-win-x64;' + $root + '/git/bin;' + $root + '/git/usr/bin;' + $env:PATH
$env:VIRC = './bin/virc.exe'
$env:BOOTSTRAP_VIRC = './bin/virc.exe'
$env:VIR_SYSROOT = $repo
$env:TYPE_SAFETY_CONTRACT_TARGET = 'windows-x86_64'
$env:MEMORY_CONTRACT_TARGET = 'windows-x86_64'
$env:PYTHONIOENCODING = 'utf-8'
$env:LANG = 'C.UTF-8'

Get-FileHash ($repo + '/run_tests.sh'),($repo + '/bin/virc.exe') -Algorithm SHA256 | Select-Object Path,Hash | ConvertTo-Json | Set-Content -Encoding UTF8 ($root + '/input-hashes.json')
$bash = $root + '/git/bin/bash.exe'
Set-Location $repo
& $bash -c 'uname -a; command -v bash perl sed awk grep python3 node; python3 --version; node --version; ./bin/virc.exe --version; ./bin/virc.exe --print-sysroot' 2>&1 | Out-File -Encoding UTF8 ($root + '/environment.log')

$processOptions = @{
    FilePath = $bash; ArgumentList = @('run_tests.sh', 'min')
    WorkingDirectory = $repo; NoNewWindow = $true; PassThru = $true
    RedirectStandardOutput = ($root + '/run_tests-min.stdout.log')
    RedirectStandardError = ($root + '/run_tests-min.stderr.log')
}
$timer = [Diagnostics.Stopwatch]::StartNew()
$process = Start-Process @processOptions
$null = $process.Handle
@{ bashPid = $process.Id; root = $root; command = 'bash run_tests.sh min' } | ConvertTo-Json | Set-Content -Encoding UTF8 ($root + '/running.json')
Write-Output ('RUN_TESTS_STARTED pid=' + $process.Id)
$process.WaitForExit()
$process.Refresh()
$timer.Stop()
@{
    command = 'bash run_tests.sh min'; exitCode = $process.ExitCode
    elapsedSeconds = $timer.Elapsed.TotalSeconds; root = $root
    compilerVersion = '2026.2.11'; scriptChanged = $false
} | ConvertTo-Json | Set-Content -Encoding UTF8 ($root + '/result.json')
Write-Output ('RUN_TESTS_FINISHED exit=' + $process.ExitCode)
exit $process.ExitCode
