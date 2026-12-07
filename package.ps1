# Packs dist\DrawPoint.ba2 and packaging\README.txt into dist\DrawPoint-<version>.zip, the file
# uploaded to Nexus Mods and attached to the GitHub Release. The version is DrawPoint.BUILD.
# The archive has the ba2 at its root, so its root is the game's Data folder. Run .\build.ps1 first.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$match = Select-String -Path src\scripts\DrawPoint.as -Pattern 'BUILD:String\s*=\s*"([^"]+)"'
if (-not $match) { throw 'BUILD not found in src\scripts\DrawPoint.as' }
$version = $match.Matches[0].Groups[1].Value
if (-not (Test-Path -LiteralPath dist\DrawPoint.ba2)) { throw 'dist\DrawPoint.ba2 not found; run .\build.ps1 first' }

$stage = 'build\package'
Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $stage | Out-Null
Copy-Item dist\DrawPoint.ba2 $stage

# CRLF, so the readme opens cleanly in Notepad.
$readme = (Get-Content packaging\README.txt) -join "`r`n"
$readme = $readme.Replace('{{VERSION}}', $version) + "`r`n"
[IO.File]::WriteAllText((Join-Path $PWD "$stage\DrawPoint_README.txt"), $readme, (New-Object System.Text.UTF8Encoding($false)))

$zip = "dist\DrawPoint-$version.zip"
Compress-Archive -Path "$stage\*" -DestinationPath $zip -Force
Write-Host "Packed $zip"
