# Builds the test add-on for meeting people at a place: MantellaMeetingTest.esp, its scripts and its list of people. It is only for testing,
# and is installed next to Mantella, never shipped with it. What it does: MeetingTest\Scripts\MantellaMeetingTest.psc.
# -Check only finds out whether everything can be built, in Windows' folder for temporary files.
# Usage: powershell -ExecutionPolicy Bypass -File .\MeetingTest\build-meeting-test.ps1 -Version 1.0.0
param(
    [string]$Version = "",
    [switch]$Check,
    [string]$GamePath = "D:\SteamLibrary\steamapps\common\Skyrim Special Edition",
    [string]$DepsPath = "D:\Modding\PapyrusDeps",
    [string]$Downloads = "D:\MO2\downloads" # Where the zip is copied for installing; empty skips the copy
)
$ErrorActionPreference = "Stop"
if (-not $Check -and -not $Version) { throw "Pass -Version, or -Check" }

$Repo = Split-Path $PSScriptRoot
$Source = Join-Path $PSScriptRoot "Scripts"
$Compiler = Join-Path $GamePath "Papyrus Compiler\PapyrusCompiler.exe"
$Imports = @(
    $Source,
    "$Repo\Scripts\Source",
    "$DepsPath\SkyUI\Scripts\Source",
    "$DepsPath\UIExtensions\scripts\source",
    "$DepsPath\PapyrusUtil\Scripts\Source",
    "$DepsPath\PapyrusExtender\Source\scripts",
    "$GamePath\Data\Scripts\Source", # SKSE, must come before vanilla
    "$GamePath\Data\Source\Scripts"  # vanilla
) -join ";"

$Name = if ($Check) { "check-{0:yyyyMMdd_HHmmss}" -f (Get-Date) } else { $Version }
$Base = if ($Check) { [IO.Path]::GetTempPath() } else { "$Repo\build" }
$Output = Join-Path $Base "mantella-meeting-test-$Name"
if (Test-Path $Output) { throw "$Output exists already. Use another version" }
New-Item -ItemType Directory -Force "$Output\Scripts" | Out-Null

python "$PSScriptRoot\build_meeting_test.py" $Output
if ($LASTEXITCODE -ne 0) { throw "The esp couldn't be built" }
& $Compiler $Source -all -f="TESV_Papyrus_Flags.flg" -i="$Imports" -o="$Output\Scripts" -q
if ($LASTEXITCODE -ne 0) { throw "The scripts don't compile" }
Write-Host "Built in $Output"

if (-not $Check) {
    $Zip = Join-Path $Repo "build\Mantella Meeting Test - $Version.zip"
    if (Test-Path $Zip) { throw "$Zip exists already. Use another version" }
    # Entries one by one, because Compress-Archive writes paths some mod managers can't read
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    $Archive = [IO.Compression.ZipFile]::Open($Zip, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in Get-ChildItem $Output -Recurse -File) {
            $entry = $file.FullName.Substring($Output.Length + 1).Replace("\", "/")
            [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($Archive, $file.FullName, $entry) | Out-Null
        }
    }
    finally {
        $Archive.Dispose()
    }
    if ($Downloads) { Copy-Item $Zip $Downloads }
    Write-Host "Packed as $Zip"
}
