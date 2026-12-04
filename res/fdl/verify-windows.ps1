param(
    [Parameter(Mandatory)]
    [string] $Path,
    [Parameter(Mandatory)]
    [ValidateSet('x64', 'arm64')]
    [string] $Architecture,
    [switch] $Signed
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/windows-pe.ps1"
$exe = Get-Item -LiteralPath $Path
if ($exe.Name -cne 'FDL-QuickSupport.exe') {
    throw "Unexpected filename: $($exe.Name)"
}
if ((Get-WindowsPeArchitecture -Path $exe.FullName) -ne $Architecture) {
    throw "Unexpected PE architecture: expected $Architecture"
}
$info = $exe.VersionInfo
if ($info.ProductName -cne 'FDL QuickSupport' -or $info.ProductVersion -cne '1.5.3') {
    throw "Unexpected PE product metadata: $($info.ProductName) $($info.ProductVersion)"
}
$signature = Get-AuthenticodeSignature -LiteralPath $exe.FullName
if ($Signed) {
    if ($signature.Status -ne 'Valid' -or -not $signature.SignerCertificate -or -not $signature.TimeStamperCertificate) {
        throw "Expected valid and timestamped Authenticode signature, got $($signature.Status)"
    }
    $publisher = $signature.SignerCertificate.GetNameInfo(
        [System.Security.Cryptography.X509Certificates.X509NameType]::SimpleName,
        $false
    )
    if ($publisher -cne 'SignPath Foundation') {
        throw "Unexpected signer: $publisher"
    }
}
elseif ($signature.Status -ne 'NotSigned') {
    throw "The QA input must be unsigned, got $($signature.Status)"
}

$sha256 = (Get-FileHash -LiteralPath $exe.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
if ($Signed) {
    $outputName = "FDL-QuickSupport-1.5.3-$Architecture.exe"
    Move-Item -LiteralPath $exe.FullName -Destination (Join-Path $exe.DirectoryName $outputName)
}
else {
    $outputName = $exe.Name
}
"$sha256  $outputName" | Set-Content -LiteralPath (Join-Path $exe.DirectoryName 'SHA256SUMS.txt')
