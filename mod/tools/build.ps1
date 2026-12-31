# Rebuilds run\data.win from the clean game\data.win. Never writes to the Steam install.
# UndertaleModTool folder: first line of mod\tools\local.txt, or the UTMT_DIR variable.
$ErrorActionPreference = 'Stop'

$tools = $PSScriptRoot
$mod = Split-Path $tools -Parent
$work = Split-Path $mod -Parent
$install = Split-Path $work -Parent
$build = Join-Path $mod 'build'
$run = Join-Path $work 'run'
$clean = Join-Path $work 'game\data.win'

$utmt = $env:UTMT_DIR
$local = Join-Path $tools 'local.txt'
if (Test-Path $local) { $utmt = (Get-Content $local -TotalCount 1).Trim() }
if (-not $utmt -or -not (Test-Path (Join-Path $utmt 'UndertaleModLib.dll'))) {
    throw "UndertaleModTool folder not found. Put its path in $local"
}
if (-not (Test-Path $clean)) { throw "Missing clean file: $clean" }

$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$csc = & $vswhere -latest -products * -find 'MSBuild\**\Roslyn\csc.exe' | Select-Object -First 1
if (-not $csc) { throw 'C# compiler not found (install Visual Studio or its Build Tools).' }

# A private copy of UndertaleModTool whose main program is replaced by Build.cs.
$host_ = Join-Path $build 'utmt'
if (-not (Test-Path (Join-Path $host_ 'UndertaleModTool.exe'))) {
    New-Item -ItemType Directory -Force $host_ | Out-Null
    Copy-Item "$utmt\*.dll", "$utmt\*.json", "$utmt\UndertaleModTool.exe" $host_
}
$refs = Get-ChildItem "$utmt\*.dll" |
    Where-Object { $_.Name -match '^(System\..*|UndertaleModLib|Underanalyzer|netstandard|mscorlib)\.dll$' -and $_.Name -notmatch 'Native' } |
    ForEach-Object { "-r:$($_.FullName)" }
& $csc -nologo -nostdlib -noconfig -target:exe "-out:$host_\UndertaleModTool.dll" $refs "$tools\Build.cs"
if ($LASTEXITCODE -ne 0) { throw 'Compiling Build.cs failed.' }

# Game files next to the patched data.win
New-Item -ItemType Directory -Force $run | Out-Null
foreach ($f in Get-ChildItem $install -File) {
    if ($f.Name -eq 'data.win') { continue }
    $dest = Join-Path $run $f.Name
    if (-not (Test-Path $dest)) { Copy-Item $f.FullName $dest }
}

$out = Join-Path $run 'data.win'
if (Test-Path $out) { Remove-Item $out }   # so a failed build can't leave an old one behind
$log = Join-Path $build 'build_log.txt'
$argLine = "`"$clean`" `"$mod`" `"$out`" `"$log`""
$p = Start-Process (Join-Path $host_ 'UndertaleModTool.exe') -ArgumentList $argLine -Wait -PassThru
Get-Content $log
if ($p.ExitCode -ne 0 -or -not (Test-Path $out)) { Write-Host 'BUILD FAILED' -ForegroundColor Red; exit 1 }
Write-Host "BUILD OK  version $((Get-Content (Join-Path $mod 'VERSION')).Trim())" -ForegroundColor Green
Write-Host "Run: $run\TOP NEP.exe"
