# Builds the test add-on for the people of a story in the journal: MantellaJournalTest.esp and its script. It is only for testing, and is
# installed next to Mantella, never shipped with it. What it does: JournalTest\Scripts\MantellaJournalTest.psc.
# Usage: powershell -ExecutionPolicy Bypass -File .\JournalTest\build-journal-test.ps1 -Version 0.3
param(
    [Parameter(Mandatory = $true)][string]$Version,
    [string]$GamePath = "D:\SteamLibrary\steamapps\common\Skyrim Special Edition",
    [string]$DepsPath = "D:\Modding\PapyrusDeps",
    [string]$Downloads = "D:\MO2\downloads" # Where the zip is copied for installing; empty skips the copy
)
$ErrorActionPreference = "Stop"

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

$Output = "$Repo\build\mantella-journal-test-$Version"
$Zip = "$Repo\build\Mantella Journal Test - $Version.zip"
if ((Test-Path $Output) -or (Test-Path $Zip)) { throw "Version $Version exists already. Use another one" }
New-Item -ItemType Directory -Force "$Output\Scripts" | Out-Null

python "$PSScriptRoot\build_journal_test.py" $Output
if ($LASTEXITCODE -ne 0) { throw "The esp couldn't be built" }
& $Compiler $Source -all -f="TESV_Papyrus_Flags.flg" -i="$Imports" -o="$Output\Scripts" -q
if ($LASTEXITCODE -ne 0) { throw "The script doesn't compile" }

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
