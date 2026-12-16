param([Parameter(Mandatory)][ipaddress]$PhoneIP)
# Send simulated Beach Cave readings for 15 seconds from one UDP port.
$client = [System.Net.Sockets.UdpClient]::new()
try {
    $client.Connect($PhoneIP, 49520)
    for ($i = 0; $i -lt 15; $i++) {
        [byte[]]$packet = [Text.Encoding]::ASCII.GetBytes('PMD1') +
            [BitConverter]::GetBytes([uint32](600 + 60 * $i)) + @(1, (3 + [int]($i -ge 8)))
        [void]$client.Send($packet, $packet.Length)
        Start-Sleep -Seconds 1
    }
} finally { $client.Dispose() }
