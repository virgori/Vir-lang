$ErrorActionPreference = 'Stop'
$root = 'C:/Users/virtest/AppData/Local/Temp/vir-run-tests-20261106-78424f2d'
$repo = $root + '/repo'
$compiler = $repo + '/bin/virc.exe'
$results = @()
foreach ($test in @('tests/opt_structural/pre_positive.vri', 'tests/bootstrap_codegen/utf8_comment_and_string.vri')) {
    $name = [IO.Path]::GetFileNameWithoutExtension($test)
    $binary = $root + '/probe-' + $name + '.exe'
    $source = $repo + '/' + $test
    $arguments = @($source, '--sysroot', $repo, '--target', 'windows-x86_64', '-O0', '-q', '-o', $binary)
    $argumentLine = ($arguments | ForEach-Object { '"' + $_ + '"' }) -join ' '
    $compile = Start-Process $compiler -ArgumentList $argumentLine -WorkingDirectory $repo -NoNewWindow -PassThru -RedirectStandardOutput ($root + '/probe-' + $name + '.compile.stdout.log') -RedirectStandardError ($root + '/probe-' + $name + '.compile.stderr.log')
    $null = $compile.Handle
    $compile.WaitForExit()
    $compile.Refresh()
    if ($compile.ExitCode -ne 0) { throw ('Probe compile failed: ' + $name) }
    $stdout = $root + '/probe-' + $name + '.run.stdout.log'
    $run = Start-Process $binary -WorkingDirectory $repo -NoNewWindow -PassThru -RedirectStandardOutput $stdout -RedirectStandardError ($root + '/probe-' + $name + '.run.stderr.log')
    $null = $run.Handle
    $run.WaitForExit()
    $run.Refresh()
    $results += @{
        source = $test; compileExit = $compile.ExitCode; runExit = $run.ExitCode
        outputBytes = (Get-Item $stdout).Length
        output = [IO.File]::ReadAllText($stdout, [Text.Encoding]::UTF8)
    }
}
$results | ConvertTo-Json | Set-Content -Encoding UTF8 ($root + '/output-probes.json')
$results | ConvertTo-Json
