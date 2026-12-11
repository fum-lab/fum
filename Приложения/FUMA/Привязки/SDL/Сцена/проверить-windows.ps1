param(
    [Parameter(Mandatory = $true)][string]$SdlInclude,
    [Parameter(Mandatory = $true)][string]$SdlLibrary,
    [Parameter(Mandatory = $true)][string]$SdlBin,
    [switch]$Visible
)
$ErrorActionPreference = 'Stop'
if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
    throw 'Windows is required'
}
$SdlInclude = (Resolve-Path -LiteralPath $SdlInclude).Path
$SdlLibrary = (Resolve-Path -LiteralPath $SdlLibrary).Path
$SdlBin = (Resolve-Path -LiteralPath $SdlBin).Path
foreach ($file in @((Join-Path $SdlInclude 'SDL3/SDL.h'),
                    (Join-Path $SdlLibrary 'SDL3.lib'),
                    (Join-Path $SdlBin 'SDL3.dll'))) {
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { throw "Missing $file" }
}

$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../../../..')).Path
$shared = Join-Path $root 'Приложения/FUMA/macOS/Sources/FUMTextWindow'
$runtime = Join-Path $root 'Прототипы/память-структурирующих-операторов'
$scratch = Join-Path ([IO.Path]::GetTempPath()) ('fuma-scene-' + [Guid]::NewGuid().ToString('N'))
$sources = Join-Path $scratch 'Sources'
$program = Join-Path $sources 'ПроверкаСцены'
New-Item -ItemType Directory -Path $program | Out-Null
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'CSDL3') -Destination $sources -Recurse
foreach ($source in @('ПолотноСцены.swift', 'Проверка.swift')) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $source) -Destination $program
}
foreach ($source in @('ГеометрияКнопкиСцены.swift', 'ПереходКнопкиСцены.swift', 'ЦветКнопкиСцены.swift')) {
    Copy-Item -LiteralPath (Join-Path $shared $source) -Destination $program
}
@'
// swift-tools-version: 6.0
import Foundation
import PackageDescription

let environment = ProcessInfo.processInfo.environment
let package = Package(
    name: "ПроверкаСценыSDL",
    dependencies: [.package(name: "FUMStructuringOperatorMemory", path: environment["FUMA_SCENE_RUNTIME_SOURCE"]!)],
    targets: [
        .systemLibrary(name: "CSDL3"),
        .executableTarget(name: "ПроверкаСцены", dependencies: [
            "CSDL3", .product(name: "FUMStructuringOperatorMemory", package: "FUMStructuringOperatorMemory")
        ], swiftSettings: [.unsafeFlags([
            "-strict-concurrency=complete", "-warnings-as-errors",
            "-Xcc", "-I", "-Xcc", environment["FUMA_SCENE_SDL_INCLUDE"]!
        ])], linkerSettings: [.unsafeFlags(["-L", environment["FUMA_SCENE_SDL_LIBRARY"]!])])
    ]
)
'@ | Set-Content -LiteralPath (Join-Path $scratch 'Package.swift') -Encoding utf8NoBOM

$keys = @('FUMA_SCENE_RUNTIME_SOURCE', 'FUMA_SCENE_SDL_INCLUDE', 'FUMA_SCENE_SDL_LIBRARY', 'SDL_VIDEODRIVER', 'PATH')
$previous = @{}
foreach ($key in $keys) { $previous[$key] = [Environment]::GetEnvironmentVariable($key, 'Process') }
try {
    $env:FUMA_SCENE_RUNTIME_SOURCE = $runtime
    $env:FUMA_SCENE_SDL_INCLUDE = $SdlInclude
    $env:FUMA_SCENE_SDL_LIBRARY = $SdlLibrary
    $env:PATH = "$SdlBin;$env:PATH"
    $swiftArgs = @('run', '--package-path', $scratch, 'ПроверкаСцены',
                   (Join-Path $root 'fuma/packages/переход-сцены/определение.json'))
    if ($Visible) {
        $env:SDL_VIDEODRIVER = 'windows'
        $swiftArgs += '--окно'
    } else {
        $env:SDL_VIDEODRIVER = 'dummy'
    }
    Write-Host "Windows build: $scratch"
    & swift @swiftArgs
    if ($LASTEXITCODE -ne 0) { throw "Swift exited with $LASTEXITCODE" }
} finally {
    foreach ($key in $keys) { [Environment]::SetEnvironmentVariable($key, $previous[$key], 'Process') }
}
