<#
Builds the Windows release in dist/:
  air-monitor-<version>-windows-x64.zip   the app with everything it needs
  AirMonitorSetup.exe                     downloads exactly that zip and installs it

  powershell -ExecutionPolicy Bypass -File tools/windows/build_setup.ps1

Both files go to the GitHub release v<version>. The setup carries the zip's
SHA-256, so a zip built later needs a setup built with it.
#>
param(
    [string] $Flutter = 'C:\flutter\bin\flutter.bat',
    # Compilers write source paths into the files. A neutral place keeps the
    # name of the Windows account out of what everyone downloads. It is also
    # why the app may run during the build. Safe to delete afterwards.
    [string] $BuildRoot = 'C:\am-build',
    # Pack what an earlier build left there.
    [switch] $SkipApp,
    # A debug setup can take the zip from AIR_MONITOR_TEST_PACKAGE instead of the internet.
    [ValidateSet('Release', 'Debug')] [string] $Configuration = 'Release'
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$source = "$BuildRoot\src"
$app = "$source\apps\air_monitor"
$dist = "$root\dist"

function Assert-Exit([string] $What) { if ($LASTEXITCODE -ne 0) { throw "$What failed ($LASTEXITCODE)" } }

$version = [regex]::Match((Get-Content "$root\apps\air_monitor\pubspec.yaml" -Raw), '(?m)^version:\s*(\d+\.\d+\.\d+)').Groups[1].Value
if (-not $version) { throw 'No version in pubspec.yaml' }

if (-not $SkipApp) {
    if (Test-Path $source) { Remove-Item -LiteralPath $source -Recurse -Force }
    foreach ($file in git -C $root -c core.quotepath=off ls-files -co --exclude-standard) {
        if (-not (Test-Path -LiteralPath "$root\$file")) { continue }
        $copy = "$source\$file"
        New-Item -ItemType Directory -Force (Split-Path $copy) | Out-Null
        Copy-Item -LiteralPath "$root\$file" $copy
    }
    $env:PUB_CACHE = "$BuildRoot\pub"
    Push-Location $app
    try {
        & $Flutter pub get --enforce-lockfile; Assert-Exit 'flutter pub get'
        & $Flutter build windows --release; Assert-Exit 'flutter build'
    }
    finally { Pop-Location }
}
$release = "$app\build\windows\x64\runner\Release"

# Nothing that leads to a person goes out.
$latin = [Text.Encoding]::GetEncoding(28591)
foreach ($file in Get-ChildItem $release -Recurse -File) {
    $text = $latin.GetString([IO.File]::ReadAllBytes($file.FullName)).Replace("`0", '')
    if ($text.IndexOf("Users\$env:USERNAME", [StringComparison]::OrdinalIgnoreCase) -ge 0 -or $text.IndexOf("Users/$env:USERNAME", [StringComparison]::OrdinalIgnoreCase) -ge 0) {
        throw "$($file.Name) holds the name of this Windows account"
    }
}

# Microsoft's C++ runtime next to the app: a clean Windows does not have it,
# and installing it for the whole PC would need an administrator.
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$crt = & $vswhere -products * -property installationPath |
    ForEach-Object { Get-ChildItem "$_\VC\Redist\MSVC\*\x64\Microsoft.VC*.CRT" -Directory -ErrorAction SilentlyContinue } |
    Where-Object { $_.Parent.Parent.Name -match '^\d' } |
    Sort-Object { [version] $_.Parent.Parent.Name } | Select-Object -Last 1
if (-not $crt) { throw 'No Visual C++ redistributable files' }

New-Item -ItemType Directory -Force $dist | Out-Null
$name = "air-monitor-$version-windows-x64.zip"
$zip = "$dist\$name"
if (Test-Path $zip) { Remove-Item $zip }

$files = @(Get-ChildItem $release -Recurse -File | ForEach-Object {
        [pscustomobject]@{ Path = $_.FullName; Entry = $_.FullName.Substring($release.Length + 1).Replace('\', '/') } })
$files += 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll' | ForEach-Object {
    [pscustomobject]@{ Path = (Get-Item "$($crt.FullName)\$_").FullName; Entry = $_ } }

Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$unpacked = 0
$archive = [IO.Compression.ZipFile]::Open($zip, 'Create')
try {
    foreach ($file in $files | Sort-Object Entry -Unique) {
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $file.Path, $file.Entry, 'Optimal') | Out-Null
        $unpacked += (Get-Item $file.Path).Length
    }
}
finally { $archive.Dispose() }

$hash = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLowerInvariant()
$size = (Get-Item $zip).Length

$setup = "$root\apps\windows_setup"
& dotnet build "$setup\AirMonitorSetup.csproj" -c $Configuration --nologo -v quiet `
    "-p:Version=$version" `
    "-p:PackageUrl=https://github.com/matematik1/air-monitor/releases/download/v$version/$name" `
    "-p:PackageSha256=$hash" "-p:PackageSize=$size" "-p:UnpackedSize=$unpacked"
Assert-Exit 'dotnet build'
$out = if ($Configuration -eq 'Debug') { "$dist\debug" } else { $dist }
New-Item -ItemType Directory -Force $out | Out-Null
Copy-Item "$setup\bin\$Configuration\net48\AirMonitorSetup.exe" $out -Force

"$name  $([math]::Round($size / 1MB, 1)) MB  sha256 $hash"
"AirMonitorSetup.exe  $([math]::Round((Get-Item "$out\AirMonitorSetup.exe").Length / 1KB)) KB"
