# Simulates a firewall blocking one connection on each of 30 ports
param([Parameter(Mandatory)][string]$Target)

$udp = New-Object System.Net.Sockets.UdpClient
foreach ($port in 20..49) {
    $ts = (Get-Date).ToString("MMM dd HH:mm:ss", [Globalization.CultureInfo]::InvariantCulture)
    $msg = "<134>$ts fw01 filter: action=block src=203.0.113.50 spt=51515 dst=192.168.17.10 dpt=$port proto=tcp"
    $bytes = [Text.Encoding]::ASCII.GetBytes($msg)
    $udp.Send($bytes, $bytes.Length, $Target, 5514) | Out-Null
    Start-Sleep -Milliseconds 100
}
$udp.Close()
