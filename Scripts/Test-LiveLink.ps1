param(
    [Parameter(Mandatory)][ipaddress]$PhoneIP,
    [ValidateSet('PMD1', 'PMD2')][string]$Protocol = 'PMD1'
)

function Set-MapRect([byte[]]$buf, [int]$x0, [int]$y0, [int]$x1, [int]$y1) {
    for ($y = $y0; $y -le $y1; $y++) {
        for ($x = $x0; $x -le $x1; $x++) {
            $bit = $y * 56 + $x
            $buf[64 + ($bit -shr 3)] = $buf[64 + ($bit -shr 3)] -bor (1 -shl ($bit -band 7))
        }
    }
}

function Write-U16LE([byte[]]$buf, [int]$offset, [int]$val) {
    $buf[$offset] = [byte]($val -band 0xFF)
    $buf[$offset + 1] = [byte](($val -shr 8) -band 0xFF)
}

# Send simulated Beach Cave readings for 15 seconds from one UDP port.
$client = [System.Net.Sockets.UdpClient]::new()
try {
    $client.Connect($PhoneIP, 49520)
    for ($i = 0; $i -lt 15; $i++) {
        [uint32]$frame = 600 + 60 * $i
        [byte]$dungeon = 1
        [byte]$floor = 3 + [int]($i -ge 8)

        if ($Protocol -eq 'PMD1') {
            [byte[]]$packet = [Text.Encoding]::ASCII.GetBytes('PMD1') +
                [BitConverter]::GetBytes($frame) + @($dungeon, $floor)
        } else {
            [byte[]]$packet = New-Object byte[] 288
            [Array]::Copy([Text.Encoding]::ASCII.GetBytes('PMD2'), 0, $packet, 0, 4)
            [Array]::Copy([BitConverter]::GetBytes($frame), 0, $packet, 4, 4)
            $packet[8] = $dungeon
            $packet[9] = $floor
            $packet[10] = 0x07 # hasParty | hasMinimap | stairsVisible
            $packet[11] = 2    # 2 party members

            # Simulated progressive room exploration & walking leader
            $step = $i % 8
            $px = 10 + $step * 4
            $py = 12 + [int]($step -ge 4) * 3
            $packet[12] = [byte]$px
            $packet[13] = [byte]$py
            $packet[14] = 43
            $packet[15] = 16

            # Slot 0: Shinx (internal 438 -> Dex #403) Lv.45 Leader
            Write-U16LE $packet 16 438
            $packet[18] = 45
            $packet[19] = 1
            Write-U16LE $packet 20 ([Math]::Max(30, 122 - $i * 4))
            Write-U16LE $packet 22 122
            Write-U16LE $packet 24 ([Math]::Max(10, 95 - $i))
            Write-U16LE $packet 26 100

            # Slot 1: Female Skitty (internal 928 -> Dex #300) Lv.43 Partner
            Write-U16LE $packet 28 928
            $packet[30] = 43
            $packet[31] = 0
            Write-U16LE $packet 32 ([Math]::Max(40, 129 - $i * 2))
            Write-U16LE $packet 34 129
            Write-U16LE $packet 36 100
            Write-U16LE $packet 38 100

            # Uncover Room 1, Corridor, Room 2, Corridor, Stairs Room as player advances
            Set-MapRect $packet 6 8 16 16
            if ($step -ge 1) { Set-MapRect $packet 17 12 24 13 }
            if ($step -ge 2) { Set-MapRect $packet 24 9 34 17 }
            if ($step -ge 4) { Set-MapRect $packet 35 14 39 15 }
            if ($step -ge 5) { Set-MapRect $packet 39 12 48 20 }
        }

        [void]$client.Send($packet, $packet.Length)
        Start-Sleep -Seconds 1
    }
} finally { $client.Dispose() }
