$ErrorActionPreference = 'Stop'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'start-db.ps1')
if ($LASTEXITCODE -ne 0) { throw 'Database startup failed.' }
$toolsDirectory = Join-Path (Split-Path $PSScriptRoot -Parent) '.tools'
Push-Location $PSScriptRoot
try {
    & (Join-Path $toolsDirectory 'apache-maven-3.9.11/bin/mvn.cmd') -B -ntp "-Dmaven.repo.local=$toolsDirectory/m2" javafx:run
    if ($LASTEXITCODE -ne 0) { throw 'Application startup failed.' }
} finally {
    Pop-Location
}
