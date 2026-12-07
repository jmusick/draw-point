param(
    [string]$Ffdec = 'C:\Program Files (x86)\FFDec\ffdec-cli.exe'
)

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

if (-not (Test-Path -LiteralPath $Ffdec)) {
    throw "JPEXS Free Flash Decompiler not found at $Ffdec. Pass -Ffdec with its CLI or jar path."
}

New-Item -ItemType Directory -Force build, dist | Out-Null
python -I tools\make_skeleton.py build\skeleton.swf DrawPoint
if ($LASTEXITCODE) { throw 'Could not create the SWF skeleton.' }

$movie = 'build\DrawPoint.swf'
if (Test-Path -LiteralPath $movie) { Remove-Item -LiteralPath $movie }
$compilerArgs = @('-importScript', 'build\skeleton.swf', $movie, 'src')
if ($Ffdec.EndsWith('.jar', [StringComparison]::OrdinalIgnoreCase)) {
    $compilerOutput = & java -jar $Ffdec @compilerArgs 2>&1
} else {
    $compilerOutput = & $Ffdec @compilerArgs 2>&1
}
$compilerExit = $LASTEXITCODE
$compilerOutput | Set-Content -LiteralPath build\ffdec.log
if ($compilerExit -or -not (Test-Path -LiteralPath $movie) -or $compilerOutput -match 'error|exception') {
    $compilerOutput
    throw 'Could not compile DrawPoint.swf. See build\ffdec.log.'
}

$archive = 'dist\DrawPoint.ba2'
python -I tools\ba2.py pack $archive "Interface/DrawPoint.swf=$movie"
if ($LASTEXITCODE) { throw 'Could not package the BA2 archive.' }
python -I tools\ba2.py list $archive
if ($LASTEXITCODE) { throw 'Could not read the packaged BA2 archive.' }

$release = 'dist\DrawPoint.zip'
Compress-Archive -LiteralPath $archive, 'README.md' -DestinationPath $release -Force
Write-Host "Built $release"
