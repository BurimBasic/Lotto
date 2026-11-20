[CmdletBinding()]
param(
    [string]$BuildDirectory,
    [string]$OutputDirectory,
    [string]$CompilerPath,
    [string]$Version = '0.1.0'
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
if (-not $BuildDirectory) { $BuildDirectory = Join-Path $projectRoot 'Builds\Windows' }
if (-not $OutputDirectory) { $OutputDirectory = Join-Path $projectRoot 'dist' }
$buildRoot = (Resolve-Path -LiteralPath $BuildDirectory).Path.TrimEnd('\')
$outputRoot = [IO.Path]::GetFullPath($OutputDirectory)
foreach ($required in @('VelvetLoto.exe', 'UnityPlayer.dll', 'VelvetLoto_Data')) {
    if (-not (Test-Path -LiteralPath (Join-Path $buildRoot $required))) { throw "Incomplete game build: $required" }
}
if ($outputRoot -eq $buildRoot -or $outputRoot.StartsWith($buildRoot + '\', [StringComparison]::OrdinalIgnoreCase)) {
    throw 'The installer output directory must be outside the game directory.'
}
if (-not $CompilerPath) {
    $compiler = Get-Command makensis.exe -ErrorAction SilentlyContinue
    if ($compiler) { $CompilerPath = $compiler.Source }
    elseif ($env:NSISDIR) { $CompilerPath = Join-Path $env:NSISDIR 'makensis.exe' }
    elseif (Test-Path -LiteralPath 'C:\Program Files (x86)\NSIS\makensis.exe') { $CompilerPath = 'C:\Program Files (x86)\NSIS\makensis.exe' }
    else { throw 'Install NSIS 3.13 or pass -CompilerPath with the full path to makensis.exe.' }
}
$CompilerPath = (Resolve-Path -LiteralPath $CompilerPath).Path
New-Item -ItemType Directory -Force -Path $outputRoot | Out-Null
$setupPath = Join-Path $outputRoot 'LOTTO-Setup-x64.exe'
if (Test-Path -LiteralPath $setupPath) { throw "Installer already exists: $setupPath" }
$support = Join-Path $outputRoot '.installer-build'
New-Item -ItemType Directory -Force -Path $support | Out-Null
$manifest = Join-Path $support 'UninstallFiles.nsh'
$files = @(Get-ChildItem -LiteralPath $buildRoot -Recurse -File)
if ($files.Count -eq 0) { throw 'The game directory is empty.' }
$lines = New-Object 'Collections.Generic.List[string]'
foreach ($file in $files) {
    $relative = $file.FullName.Substring($buildRoot.Length + 1)
    if ($relative -match '[\r\n"$]') { throw "Unsupported payload filename: $relative" }
    $lines.Add('Delete "$INSTDIR\' + $relative + '"')
}
$directories = @(Get-ChildItem -LiteralPath $buildRoot -Recurse -Directory | Sort-Object { $_.FullName.Length } -Descending)
foreach ($directory in $directories) {
    $relative = $directory.FullName.Substring($buildRoot.Length + 1)
    if ($relative -match '[\r\n"$]') { throw "Unsupported payload directory: $relative" }
    $lines.Add('RMDir "$INSTDIR\' + $relative + '"')
}
[IO.File]::WriteAllLines($manifest, $lines, (New-Object Text.UTF8Encoding($true)))
$sizeKB = [Math]::Ceiling(($files | Measure-Object -Property Length -Sum).Sum / 1024)
& $CompilerPath /V2 /INPUTCHARSET UTF8 "/DPAYLOAD_DIR=$buildRoot" "/DOUTPUT_FILE=$setupPath" "/DUNINSTALL_MANIFEST=$manifest" "/DAPP_VERSION=$Version" "/DPAYLOAD_SIZE_KB=$sizeKB" (Join-Path $projectRoot 'Installer\LOTTO.nsi')
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $setupPath)) { throw 'Installer compilation failed.' }
$hash = (Get-FileHash -LiteralPath $setupPath -Algorithm SHA256).Hash.ToLowerInvariant()
[IO.File]::WriteAllText($setupPath + '.sha256', "$hash  LOTTO-Setup-x64.exe`n", (New-Object Text.UTF8Encoding($false)))
Write-Output "Ready: $setupPath"
Write-Output "Files included: $($files.Count)"
Write-Output "SHA256: $hash"
