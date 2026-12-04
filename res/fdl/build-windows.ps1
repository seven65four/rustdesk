$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true

Push-Location (Join-Path $PSScriptRoot '../..')
try {
    foreach ($generated in @('src/bridge_generated.rs', 'flutter/lib/generated_bridge.dart')) {
        if (-not (Test-Path -LiteralPath $generated -PathType Leaf)) {
            throw "Missing Flutter/Rust bridge output: $generated"
        }
    }

    python build.py --portable --flutter --skip-portable-pack --hwcodec --vram

    $bundle = (Resolve-Path 'flutter/build/windows/x64/runner/Release').Path
    $upstreamExe = Join-Path $bundle 'rustdesk.exe'
    $innerExe = Join-Path $bundle 'FDLQuickSupport.exe'
    if (-not (Test-Path -LiteralPath $upstreamExe -PathType Leaf)) {
        throw "Missing Flutter executable: $upstreamExe"
    }
    Move-Item -LiteralPath $upstreamExe -Destination $innerExe -Force

    python -m pip install brotli==1.1.0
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
