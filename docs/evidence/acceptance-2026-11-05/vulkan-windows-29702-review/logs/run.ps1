$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Get-CimInstance Win32_VideoController | Select-Object Name, DriverVersion | Format-List
$failed = 0
foreach ($level in 0..3) {
    foreach ($test in @('test_gpu_vulkan_smoke', 'test_gpu_vulkan_gemv_comprehensive_matrix')) {
        $name = "$test-O$level"
        $output = Join-Path $root "$name.run.log"
        & (Join-Path $root "$name.exe") *> $output
        $code = $LASTEXITCODE
        Write-Output "$name exit=$code"
        if ($code -ne 0) { $failed += 1 }
    }
}
exit $failed
