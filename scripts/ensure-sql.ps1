# Bật Docker Desktop nếu đang tắt, rồi chạy SQL Server của dự án.
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")

function Test-Docker {
  docker info *> $null
  return $LASTEXITCODE -eq 0
}

if (-not (Test-Docker)) {
  $candidates = @(
    "$env:ProgramFiles\Docker\Docker\Docker Desktop.exe",
    "$env:LOCALAPPDATA\Programs\DockerDesktop\Docker Desktop.exe"
  )
  $exe = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
  if (-not $exe) {
    throw "Không tìm thấy Docker Desktop. Hãy cài Docker rồi chạy lại task."
  }
  Write-Host "Đang mở Docker Desktop..."
  Start-Process $exe
  $ready = $false
  for ($i = 1; $i -le 40; $i++) {
    Start-Sleep -Seconds 3
    if (Test-Docker) { $ready = $true; break }
    Write-Host "Chờ Docker... $i"
  }
  if (-not $ready) { throw "Docker chưa sẵn sàng." }
}

docker compose up -d
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "Chờ SQL Server..."
$ready = $false
for ($i = 1; $i -le 40; $i++) {
  $tcp = New-Object System.Net.Sockets.TcpClient
  try {
    $wait = $tcp.BeginConnect("127.0.0.1", 1433, $null, $null)
    if ($wait.AsyncWaitHandle.WaitOne(500) -and $tcp.Connected) { $ready = $true; break }
  } catch {
  } finally {
    $tcp.Close()
  }
  Start-Sleep -Seconds 2
}
if (-not $ready) { throw "SQL Server chưa mở cổng 1433." }
Write-Host "SQL Server sẵn sàng."
