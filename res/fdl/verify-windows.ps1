param(
    [Parameter(Mandatory)]
    [string] $Path,
    [switch] $Signed
)

$ErrorActionPreference = 'Stop'
$exe = Get-Item -LiteralPath $Path
if ($exe.Name -cne 'FDL-QuickSupport.exe') {
    throw "Unexpected filename: $($exe.Name)"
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
"$sha256  $($exe.Name)" | Set-Content -LiteralPath (Join-Path $exe.DirectoryName 'SHA256SUMS.txt')
