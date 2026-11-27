$ErrorActionPreference = 'Stop'
$toolsDirectory = Join-Path (Split-Path $PSScriptRoot -Parent) '.tools'
$mysqlDirectory = Join-Path $toolsDirectory 'mysql-8.4.13.1-winx64'
$serverConfig = Join-Path $toolsDirectory 'mysql.ini'
$clientConfig = Join-Path $toolsDirectory 'mysql-client.ini'
$mysqlAdmin = Join-Path $mysqlDirectory 'bin/mysqladmin.exe'
if (!(Test-Path $serverConfig) -or !(Test-Path $mysqlAdmin)) {
    throw 'The local MySQL installation is missing from .tools.'
}
& $mysqlAdmin "--defaults-file=$clientConfig" ping --silent 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host 'Project database is already running.'
    exit 0
}
Start-Process -FilePath (Join-Path $mysqlDirectory 'bin/mysqld.exe') -ArgumentList ('--defaults-file="' + $serverConfig + '"') -WindowStyle Hidden
for ($attempt = 0; $attempt -lt 30; $attempt++) {
    Start-Sleep -Seconds 1
    & $mysqlAdmin "--defaults-file=$clientConfig" ping --silent 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host 'Project database started on 127.0.0.1:3307.'
        exit 0
    }
}
throw 'MySQL did not start. Check .tools/mysql-error.log.'
