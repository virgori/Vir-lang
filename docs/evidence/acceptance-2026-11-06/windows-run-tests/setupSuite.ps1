$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = 'C:/Users/virtest/AppData/Local/Temp/vir-run-tests-20261106-78424f2d'
$archive = 'C:/Users/virtest/AppData/Local/Temp/vir-run-tests-20261106-78424f2d.tar.gz'
$expected = 'e98bb38603974d6aefb150d21f0b8326751e8053a3ca1662c09326c2e54d15ba'
if ((Get-FileHash $archive -Algorithm SHA256).Hash.ToLowerInvariant() -ne $expected) { throw 'Suite checksum mismatch' }
if (Test-Path $root) { throw 'Suite directory exists; refusing to overwrite' }
New-Item -ItemType Directory -Path $root | Out-Null
New-Item -ItemType Directory -Path ($root + '/repo') | Out-Null
New-Item -ItemType Directory -Path ($root + '/logs') | Out-Null
& tar.exe -xf $archive -C ($root + '/repo')
if ($LASTEXITCODE -ne 0) { throw 'Suite extraction failed' }
$gitUrl = 'https://github.com/git-for-windows/git/releases/download/v2.56.0.windows.4/PortableGit-2.56.0.4-64-bit.7z.exe'
$gitArchive = $root + '/PortableGit.7z.exe'
Invoke-WebRequest -UseBasicParsing -Uri $gitUrl -OutFile $gitArchive
$gitHash = (Get-FileHash $gitArchive -Algorithm SHA256).Hash.ToLowerInvariant()
if ($gitHash -ne 'b1f3e52216e2ed6882d1bebfd4d3fdf319bec40d2edbbf9fd26ec4fd3fce7ed1') { throw 'PortableGit checksum mismatch' }
$extractor = Start-Process -FilePath $gitArchive -ArgumentList @('-y', ('-o' + $root + '/git')) -PassThru -Wait -RedirectStandardOutput ($root + '/logs/git-extract.stdout.log') -RedirectStandardError ($root + '/logs/git-extract.stderr.log')
if ($extractor.ExitCode -ne 0) { throw ('PortableGit extraction failed: ' + $extractor.ExitCode) }
$bash = $root + '/git/bin/bash.exe'
if (-not (Test-Path $bash)) { throw 'Portable Bash missing' }
& $bash --version
& ($root + '/git/usr/bin/perl.exe') -v
Write-Output ('SUITE_READY ' + $root)
