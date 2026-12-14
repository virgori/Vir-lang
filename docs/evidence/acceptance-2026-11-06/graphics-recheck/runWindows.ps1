param([string]$Root = $PSScriptRoot)
$ErrorActionPreference = 'Stop'
$Root = (Resolve-Path $Root).Path
$sysroot = Join-Path $Root 'toolchain'
$logs = Join-Path $Root 'logs'
$work = Join-Path $Root 'work'
$outputs = Join-Path $Root 'outputs'
foreach ($directory in @($logs, $work, $outputs, (Join-Path $work 'tmp'), (Join-Path $work 'bin'))) {
    New-Item -ItemType Directory -Force -Path $directory | Out-Null
}
$records = New-Object System.Collections.Generic.List[object]

function Invoke-RecordedProcess {
    param([string]$Program, [string[]]$Arguments, [string]$Label, [int]$TimeoutSeconds = 60)
    $stdout = Join-Path $logs ($Label + '.stdout.log')
    $stderr = Join-Path $logs ($Label + '.stderr.log')
    $argumentLine = ($Arguments | ForEach-Object { '"' + $_ + '"' }) -join ' '
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $timedOut = $false
    $launchError = $null
    $exitCode = $null
    try {
        $processOptions = @{
            FilePath = $Program; WorkingDirectory = $work; NoNewWindow = $true
            PassThru = $true; RedirectStandardOutput = $stdout; RedirectStandardError = $stderr
        }
        if ($Arguments.Count -gt 0) { $processOptions.ArgumentList = $argumentLine }
        $process = Start-Process @processOptions
        $null = $process.Handle
        if (-not $process.WaitForExit($TimeoutSeconds * 1000)) {
            $timedOut = $true
            $process.Kill()
        }
        $process.WaitForExit()
        $process.Refresh()
        $exitCode = $process.ExitCode
    } catch {
        $launchError = $_.Exception.Message
        $launchError | Set-Content -Encoding UTF8 $stderr
    }
    $timer.Stop()
    $record = [pscustomobject]@{
        label = $Label; program = $Program; arguments = $Arguments
        exitCode = $exitCode; timedOut = $timedOut; launchError = $launchError
        elapsedSeconds = $timer.Elapsed.TotalSeconds
    }
    $records.Add($record)
    $records | ConvertTo-Json -Depth 5 | Set-Content -Encoding UTF8 (Join-Path $Root 'results.json')
    Write-Host ($Label + ' exit=' + $exitCode + ' timeout=' + $timedOut + ' error=' + $launchError)
    return $record
}

$os = Get-CimInstance Win32_OperatingSystem
[pscustomobject]@{
    operatingSystem = $os.Caption; architecture = $env:PROCESSOR_ARCHITECTURE
    root = $Root; font = 'C:/Windows/Fonts/arial.ttf'
    fontHash = (Get-FileHash 'C:/Windows/Fonts/arial.ttf' -Algorithm SHA256).Hash
} | ConvertTo-Json | Set-Content -Encoding UTF8 (Join-Path $Root 'environment.json')

$compilers = @(
    @{ Name = 'current'; Path = (Join-Path $sysroot 'bin/virc.exe'); Levels = @('O0', 'O1', 'O2', 'O3') },
    @{ Name = 'installed'; Path = 'C:/Users/virtest/.vir/bin/virc.exe'; Levels = @('O0', 'O1', 'O2', 'O3') }
)
$tests = @('win_smoke', 'win_file_io_standalone', 'test_image_core', 'test_image_draw', 'test_image_png', 'test_font_text', 'glyphAudit', 'pngTruncatedStoredAudit', 'fontEdgeAudit')
foreach ($compiler in $compilers) {
    if (-not (Test-Path $compiler.Path)) {
        Write-Host ($compiler.Name + ' compiler is unavailable; see local cross-build log')
        continue
    }
    Get-FileHash $compiler.Path -Algorithm SHA256 | Format-List | Out-File -Encoding UTF8 (Join-Path $logs ($compiler.Name + '.sha256.log'))
    $version = Invoke-RecordedProcess $compiler.Path @('--version') ($compiler.Name + '.version') 15
    if ($version.exitCode -ne 0 -or $version.timedOut -or $version.launchError) { continue }
    $null = Invoke-RecordedProcess $compiler.Path @('--sysroot', $sysroot, '--print-sysroot') ($compiler.Name + '.sysroot') 15
    foreach ($level in $compiler.Levels) {
        foreach ($test in $tests) {
            $label = $compiler.Name + '.' + $test + '.' + $level
            $source = Join-Path $Root ('sources/' + $test + '.vri')
            $binary = Join-Path $outputs ($label + '.exe')
            $compile = Invoke-RecordedProcess $compiler.Path @($source, '--sysroot', $sysroot, '--target', 'windows-x86_64', ('-' + $level), '-q', '-o', $binary) ($label + '.compile') 90
            if ($compile.exitCode -eq 0 -and -not $compile.timedOut -and -not $compile.launchError -and (Test-Path $binary)) {
                $null = Invoke-RecordedProcess $binary @() ($label + '.run') 20
            }
        }
    }
}
Write-Output 'WINDOWS_GRAPHICS_CHECK_COMPLETED'
