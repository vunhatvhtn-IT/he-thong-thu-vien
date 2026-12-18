# Bật API hoặc web. Nếu cổng đã có tiến trình thì không bật thêm.
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet("api", "web")]
  [string]$App
)

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent

function Test-Port([int]$Port) {
  $tcp = New-Object System.Net.Sockets.TcpClient
  try {
    $wait = $tcp.BeginConnect("127.0.0.1", $Port, $null, $null)
    return ($wait.AsyncWaitHandle.WaitOne(400) -and $tcp.Connected)
  } catch {
    return $false
  } finally {
    $tcp.Close()
  }
}

if ($App -eq "api") {
  $port = 5000
  $dir = Join-Path $root "backend"
  $ready = "API chạy tại http://localhost:5000/api"
} else {
  $port = 5173
  $dir = Join-Path $root "web"
  $ready = "Local: http://localhost:5173/"
}

Set-Location $dir
if (Test-Port $port) {
  Write-Host $ready
  Write-Host "Cổng $port đang chạy sẵn trên máy này."
  while ($true) { Start-Sleep -Seconds 3600 }
}

npm run dev
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
