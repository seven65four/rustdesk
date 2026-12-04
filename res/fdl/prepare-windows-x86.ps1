$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/windows-pe.ps1"

$output = New-Item -ItemType Directory -Path 'dist/x86' -Force
$download = Join-Path $env:RUNNER_TEMP 'rustdesk-1.5.3-x86-sciter.exe'
$sha256 = '5f4a42c16d0326efee52a3bb84649f2d7d08352193266e94bdc10d6a0fd75dc0'
Invoke-WebRequest -Uri 'https://github.com/rustdesk/rustdesk/releases/download/1.5.3/rustdesk-1.5.3-x86-sciter.exe' -OutFile $download
if ((Get-FileHash -LiteralPath $download -Algorithm SHA256).Hash -ine $sha256) {
    throw 'The official RustDesk x86 checksum does not match'
}
if ((Get-WindowsPeArchitecture -Path $download) -ne 'x86') {
    throw 'The official RustDesk download is not a Windows x86 executable'
}

$relay = 'relay.fdlsolutions.com.do'
$key = 'KkWV8XMzS5zm0uNatM4FamtRk7kljobQKYbi5iQweeQ='
$fileName = "FDL-QuickSupport-1.5.3-x86-host=$relay,relay=$relay,key=$key,.exe"
$exe = Join-Path $output.FullName $fileName
Copy-Item -LiteralPath $download -Destination $exe
$signature = Get-AuthenticodeSignature -LiteralPath $exe
if ($signature.Status -ne 'Valid' -or -not $signature.SignerCertificate -or -not $signature.TimeStamperCertificate) {
    throw "The original RustDesk signature could not be verified: $($signature.Status)"
}
$publisher = $signature.SignerCertificate.GetNameInfo(
    [System.Security.Cryptography.X509Certificates.X509NameType]::SimpleName,
    $false
)
if ($publisher -cne 'PURSLANE') {
    throw "Unexpected official RustDesk x86 publisher: $publisher"
}
"$sha256  $fileName" | Set-Content -LiteralPath (Join-Path $output.FullName 'SHA256SUMS.txt')
