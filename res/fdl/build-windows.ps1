param(
    [Parameter(Mandatory)]
    [ValidateSet('x64', 'arm64')]
    [string] $Architecture
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true

Push-Location (Join-Path $PSScriptRoot '../..')
try {
    foreach ($generated in @('src/bridge_generated.rs', 'flutter/lib/generated_bridge.dart')) {
        if (-not (Test-Path -LiteralPath $generated -PathType Leaf)) {
            throw "Missing Flutter/Rust bridge output: $generated"
        }
    }

    $features = @('--portable', '--flutter', '--skip-portable-pack', '--hwcodec')
    if ($Architecture -eq 'x64') {
        $features += '--vram'
    }
    python build.py @features

    $bundle = (Resolve-Path "flutter/build/windows/$Architecture/runner/Release").Path
    $upstreamExe = Join-Path $bundle 'rustdesk.exe'
    $innerExe = Join-Path $bundle 'FDLQuickSupport.exe'
    if (-not (Test-Path -LiteralPath $upstreamExe -PathType Leaf)) {
        throw "Missing Flutter executable: $upstreamExe"
    }
    Move-Item -LiteralPath $upstreamExe -Destination $innerExe -Force

    python -m pip install --only-binary=:all: brotli==1.2.1
    python libs/portable/generate.py -f "$bundle" -o libs/portable -e "$innerExe"

    $portable = 'target/release/rustdesk-portable-packer.exe'
    if (-not (Test-Path -LiteralPath $portable -PathType Leaf)) {
        throw "Missing portable executable: $portable"
    }
    New-Item -ItemType Directory -Path 'dist/unsigned' -Force | Out-Null
    Copy-Item -LiteralPath $portable -Destination 'dist/unsigned/FDL-QuickSupport.exe'
}
finally {
    Pop-Location
}
