function Get-WindowsPeArchitecture {
    param(
        [Parameter(Mandatory)]
        [string] $Path
    )

    $stream = [System.IO.File]::OpenRead($Path)
    try {
        $reader = [System.IO.BinaryReader]::new($stream)
        if ($stream.Length -lt 64 -or $reader.ReadUInt16() -ne 0x5A4D) {
            throw "Missing DOS executable header: $Path"
        }
        $stream.Position = 0x3C
        $offset = $reader.ReadUInt32()
        if ($offset -gt ($stream.Length - 6)) {
            throw "Invalid PE header offset: $Path"
        }
        $stream.Position = $offset
        if ($reader.ReadUInt32() -ne 0x4550) {
            throw "Missing PE header: $Path"
        }
        switch ($reader.ReadUInt16()) {
            332 { 'x86' }
            34404 { 'x64' }
            43620 { 'arm64' }
            default { throw "Unsupported PE architecture: $Path" }
        }
    }
    finally {
        $stream.Dispose()
    }
}
