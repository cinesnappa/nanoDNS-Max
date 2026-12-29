# Sends nanodns-max.elf to the ELF loader on your PS5 (Windows).
# Usage: powershell -ExecutionPolicy Bypass -File send-to-ps5.ps1 PS5_IP
param([string]$Ip = (Read-Host "PS5 IP address"), [int]$Port = 9021)
$ErrorActionPreference = "Stop"
$bytes = [IO.File]::ReadAllBytes((Join-Path $PSScriptRoot "nanodns-max.elf"))
try {
    $client = New-Object Net.Sockets.TcpClient($Ip, $Port)
    $stream = $client.GetStream()
    $stream.Write($bytes, 0, $bytes.Length)
    $stream.Flush()
    $client.Close()
    Write-Host "Sent. Look for the 'NanoDNS Max v1.0' pop-up on the PS5."
} catch {
    Write-Host "Could not send to ${Ip}:$Port. Is the PS5 on and the ELF loader running?"
    exit 1
}
