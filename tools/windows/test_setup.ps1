<#
Checks the setup without touching the installed app: a debug build keeps its
folders and registry keys in a place of its own.

  powershell -ExecutionPolicy Bypass -File tools/windows/build_setup.ps1 -Configuration Debug -SkipApp
  powershell -ExecutionPolicy Bypass -File tools/windows/test_setup.ps1
#>
param([string] $Folder = (Join-Path $env:TEMP 'AirMonitorSetupTest'))
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$setup = "$root\dist\debug\AirMonitorSetup.exe"
$zip = (Get-ChildItem "$root\dist\air-monitor-*-windows-x64.zip" | Sort-Object LastWriteTime | Select-Object -Last 1).FullName
$keys = 'HKCU:\Software\AirMonitorSetupTest'
$uninstall = "$keys\User\Software\Microsoft\Windows\CurrentVersion\Uninstall\AirMonitorApp"
$run = "$keys\User\Software\Microsoft\Windows\CurrentVersion\Run"

if ((Split-Path $Folder -Leaf) -ne 'AirMonitorSetupTest') { throw 'The test folder must be named AirMonitorSetupTest' }
if (Test-Path $Folder) { Remove-Item -LiteralPath $Folder -Recurse -Force }
if (Test-Path $keys) { Remove-Item -LiteralPath $keys -Recurse -Force }
New-Item -ItemType Directory $Folder | Out-Null

$env:AIR_MONITOR_TEST_FOLDER = $Folder
$env:AIR_MONITOR_TEST_PACKAGE = $zip
$place = "$Folder\LocalApplicationData\Programs\Air Monitor"
$app = "$place\app"
$failed = 0

function Check([string] $What, [bool] $Ok) {
    if ($Ok) { "  ok    $What" } else { "  WRONG $What"; $script:failed++ }
}
function Invoke-Setup([string] $File, [string] $Arguments) {
    $p = New-Object Diagnostics.Process
    $p.StartInfo = New-Object Diagnostics.ProcessStartInfo $File, $Arguments
    $p.StartInfo.UseShellExecute = $false
    $p.StartInfo.RedirectStandardError = $true
    [void] $p.Start()
    $script:said = $p.StandardError.ReadToEnd().Trim()
    $p.WaitForExit()
    $p.ExitCode
}
function Get-Leftovers { @(Get-ChildItem $place -Force -Filter '.setup-*' -ErrorAction SilentlyContinue).Count }
function Get-Print { (Get-ChildItem $app -Recurse -File | Get-FileHash | ForEach-Object Hash) -join '' }

'New installation'
Check 'succeeds' ((Invoke-Setup $setup '/quiet') -eq 0)
if ($said) { "        $said" }
Check 'app and C++ runtime are there' ((Test-Path "$app\air_monitor.exe") -and (Test-Path "$app\data\app.so") -and (Test-Path "$app\vcruntime140_1.dll") -and (Test-Path "$app\msvcp140.dll"))
$print = Get-Print
$shell = New-Object -ComObject WScript.Shell
foreach ($link in "$Folder\Programs\Air Monitor.lnk", "$Folder\DesktopDirectory\Air Monitor.lnk") {
    Check "shortcut $(Split-Path (Split-Path $link) -Leaf)" ((Test-Path $link) -and $shell.CreateShortcut($link).TargetPath -eq "$app\air_monitor.exe")
}
$item = (New-Object -ComObject Shell.Application).Namespace("$Folder\Programs").ParseName('Air Monitor.lnk')
Check 'shortcut carries the notification id' ($item.ExtendedProperty('System.AppUserModel.ID') -eq 'AirMonitorApp.AirMonitor')
$entry = Get-ItemProperty $uninstall
Check 'listed in Windows Settings' ($entry.DisplayName -eq 'Air Monitor' -and $entry.InstallLocation -eq $place -and $entry.UninstallString -eq "`"$place\AirMonitorSetup.exe`" /uninstall")
Check 'uninstaller is this setup' ((Get-FileHash "$place\AirMonitorSetup.exe").Hash -eq (Get-FileHash $setup).Hash)
Check 'no temporary files' ((Get-Leftovers) -eq 0)

'Update while the app runs, desktop icon removed'
Remove-Item -LiteralPath "$Folder\DesktopDirectory\Air Monitor.lnk"
Copy-Item "$env:SystemRoot\System32\PING.EXE" "$app\air_monitor.exe" -Force
Set-Content "$app\from_old_version.txt" 'old'
New-Item $run -Force | Out-Null
Set-ItemProperty $run AirMonitorApp 'D:\Somewhere\else\air_monitor.exe --minimized'
$running = Start-Process "$app\air_monitor.exe" '-n 200 127.0.0.1' -PassThru -WindowStyle Hidden
Check 'succeeds' ((Invoke-Setup $setup '/quiet /nodesktop') -eq 0)
Check 'the running app was closed' $running.WaitForExit(2000)
Check 'the new one goes on watching in the tray' ((Get-Content "$Folder\started.txt" -Raw).Trim() -eq "$app\air_monitor.exe --minimized")
Check 'files are exactly the new ones' ((Get-Print) -eq $print)
Check 'desktop icon stayed away' (-not (Test-Path "$Folder\DesktopDirectory\Air Monitor.lnk"))
Check 'start with Windows leads here' ((Get-ItemProperty $run).AirMonitorApp -eq "`"$app\air_monitor.exe`" --minimized")

'Changed package'
$bad = "$Folder\bad.zip"
$bytes = [IO.File]::ReadAllBytes($zip); $bytes[$bytes.Length / 2] = $bytes[$bytes.Length / 2] -bxor 1; [IO.File]::WriteAllBytes($bad, $bytes)
$env:AIR_MONITOR_TEST_PACKAGE = $bad
Check 'is refused' ((Invoke-Setup $setup '/quiet') -eq 1 -and $said.StartsWith('BadDownload'))
[IO.File]::WriteAllBytes($bad, $bytes[0..100000])
Check 'a cut one too' ((Invoke-Setup $setup '/quiet') -eq 1 -and $said.StartsWith('BadDownload'))
[IO.File]::WriteAllBytes($bad, $bytes + $bytes[0..100000])
Check 'a longer one too' ((Invoke-Setup $setup '/quiet') -eq 1 -and $said.StartsWith('BadDownload'))
Check 'the installed app is unharmed' ((Get-Print) -eq $print -and (Get-Leftovers) -eq 0)
$env:AIR_MONITOR_TEST_PACKAGE = $zip

'Files in use'
$lock = [IO.File]::Open("$app\data\app.so", 'Open', 'Read', 'Read')
Check 'is reported' ((Invoke-Setup $setup '/quiet') -eq 1 -and $said.StartsWith('FilesInUse'))
Check 'a failed uninstall removes nothing' ((Invoke-Setup $setup '/uninstall /quiet') -eq 1 -and (Test-Path "$Folder\Programs\Air Monitor.lnk") -and (Test-Path $uninstall))
$lock.Close()
Check 'the installed app is unharmed' ((Get-Print) -eq $print -and (Get-Leftovers) -eq 0)

'Update that broke off halfway'
Rename-Item $app '.setup-old-test'
$env:AIR_MONITOR_TEST_PACKAGE = $bad
Check 'the old version comes back' ((Invoke-Setup $setup '/quiet') -eq 1 -and (Get-Print) -eq $print)
$env:AIR_MONITOR_TEST_PACKAGE = $zip

'Newer version installed'
Set-ItemProperty $uninstall DisplayVersion '99.0.0'
Check 'is left alone' ((Invoke-Setup $setup '/quiet') -eq 1 -and $said.StartsWith('NewerInstalled') -and (Get-Print) -eq $print)
Set-ItemProperty $uninstall DisplayVersion '1.0.0'

'Desktop that takes no icon'
Rename-Item "$Folder\DesktopDirectory" 'desktop_away'
Set-Content "$Folder\DesktopDirectory" 'a file in its place'
Check 'is refused before anything changes' ((Invoke-Setup $setup '/quiet') -eq 1 -and (Get-Print) -eq $print)
Remove-Item -LiteralPath "$Folder\DesktopDirectory"
Rename-Item "$Folder\desktop_away" 'DesktopDirectory'
New-Item -ItemType Directory "$Folder\DesktopDirectory\Air Monitor.lnk" | Out-Null
Remove-Item -LiteralPath $uninstall
Check 'an icon that cannot be placed does not stop the rest' ((Invoke-Setup $setup '/quiet') -eq 0 -and (Test-Path $uninstall))
Remove-Item -LiteralPath "$Folder\DesktopDirectory\Air Monitor.lnk"

'First installation that fails at the end'
$menu = "$Folder\Programs\Air Monitor.lnk"
Check 'removed first' ((Invoke-Setup $setup '/uninstall /quiet') -eq 0 -and -not (Test-Path $place))
New-Item -ItemType Directory $menu | Out-Null
Check 'leaves nothing behind' ((Invoke-Setup $setup '/quiet') -eq 1 -and -not (Test-Path $place) -and -not (Test-Path $uninstall))
Remove-Item -LiteralPath $menu
Check 'and works the next time' ((Invoke-Setup $setup '/quiet') -eq 0 -and (Get-Print) -eq $print)
Set-ItemProperty $run AirMonitorApp "`"$app\air_monitor.exe`" --minimized"

'Uninstall'
$both = "$Folder\CommonApplicationData\Air Monitor\app"
New-Item -ItemType Directory $both -Force | Out-Null
Copy-Item "$app\air_monitor.exe" $both
New-Item $uninstall.Replace('\User\', '\Machine\') -Force | Out-Null
Set-ItemProperty $uninstall.Replace('\User\', '\Machine\') DisplayVersion '1.0.0'
$data = "$Folder\ApplicationData\AirMonitorApp\Air Monitor"
New-Item -ItemType Directory $data -Force | Out-Null
Set-Content "$data\air_monitor.db" 'data'
Set-Content "$place\mine.txt" 'not from the setup'
$open = [IO.File]::Open("$place\AirMonitorSetup.exe", 'Open', 'Read', 'Read')
Check 'succeeds' ((Invoke-Setup "$place\AirMonitorSetup.exe" '/uninstall /quiet') -eq 0)
Start-Sleep 4
Check 'the uninstaller waits while its window is open' (Test-Path "$place\AirMonitorSetup.exe")
$open.Close()
for ($i = 0; $i -lt 40 -and (Test-Path "$place\AirMonitorSetup.exe"); $i++) { Start-Sleep -Milliseconds 500 }
Check 'app and uninstaller are gone' (-not (Test-Path $app) -and -not (Test-Path "$place\AirMonitorSetup.exe"))
Check 'shortcut and entry are gone' (-not (Test-Path $menu) -and -not (Test-Path $uninstall))
Check "start with Windows leads to everyone's copy" ((Get-ItemProperty $run).AirMonitorApp -eq "`"$both\air_monitor.exe`" --minimized")
Check "the user's data and foreign files stay" ((Test-Path "$data\air_monitor.db") -and (Test-Path "$place\mine.txt"))

'Signatures and folders'
$types = [Reflection.Assembly]::LoadFile($setup)
$any = [Reflection.BindingFlags] 'Static,NonPublic,Public'
$microsoft = $types.GetType('AirMonitor.Setup.WebView2').GetMethod('IsFromMicrosoft', $any)
$edge = "$Folder\webview2.exe"
Invoke-WebRequest 'https://go.microsoft.com/fwlink/p/?LinkId=2124703' -OutFile $edge -UseBasicParsing
Check "Microsoft's WebView2 installer is accepted" $microsoft.Invoke($null, @($edge))
$bytes = [IO.File]::ReadAllBytes($edge); $bytes[5000] = $bytes[5000] -bxor 1; [IO.File]::WriteAllBytes("$Folder\changed.exe", $bytes)
Check 'a changed one is not' (-not $microsoft.Invoke($null, @("$Folder\changed.exe")))
Check 'an unsigned one is not' (-not $microsoft.Invoke($null, @($setup)))
$safe = $types.GetType('AirMonitor.Setup.FolderGuard').GetMethod('IsSafe', $any)
Check "a folder made by a user is not trusted for everyone's app" (-not $safe.Invoke($null, @($Folder)))
Check 'ProgramData itself is not either' (-not $safe.Invoke($null, @($env:ProgramData)))

$start = $types.GetType('AirMonitor.Setup.RunningApp').GetMethod('StartFromDesktop', $any)
[void] $start.Invoke($null, @("$env:SystemRoot\System32\cmd.exe", "/c echo %CD%> `"$Folder\desktop.txt`"", $Folder))
for ($i = 0; $i -lt 20 -and -not (Test-Path "$Folder\desktop.txt"); $i++) { Start-Sleep -Milliseconds 250 }
Start-Sleep 1
Check 'the desktop starts programs for the setup' ((Get-Content "$Folder\desktop.txt" -ErrorAction SilentlyContinue) -eq $Folder)

Remove-Item Env:AIR_MONITOR_TEST_FOLDER, Env:AIR_MONITOR_TEST_PACKAGE
Remove-Item -LiteralPath $Folder -Recurse -Force
Remove-Item -LiteralPath $keys -Recurse -Force
if ($failed) { "`n$failed wrong"; exit 1 }
"`nAll right"
