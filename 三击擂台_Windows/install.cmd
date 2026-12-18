@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "ARC3_PAYLOAD=%~dp0payload"
set "ARC3_GAME=%~1"
echo Arc3 for Minecraft Java 1.21.11 / Fabric 0.18.4
echo Close Minecraft first. Select the separate game folder containing options.txt.
echo If scripts are blocked, follow README.txt to copy the files manually.
echo.
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -STA -Command ^
  "$ErrorActionPreference = 'Stop'; try {" ^
  "  $src = $env:ARC3_PAYLOAD; $dst = $env:ARC3_GAME;" ^
  "  $mods = @('Arc3.jar', 'fabric-api-0.141.3+1.21.11.jar');" ^
  "  $world = 'saves\Arc3'; $level = $world + '\level.dat'; $marker = $world + '\arc3.world';" ^
  "  $files = @(('mods\' + $mods[0]), ('mods\' + $mods[1]), $level, $marker, 'config\arc3-kiosk-v2.txt');" ^
  "  foreach ($name in $files) {" ^
  "    $path = [IO.Path]::Combine($src, $name);" ^
  "    if (![IO.File]::Exists($path) -or ($name -ne $marker -and (Get-Item -LiteralPath $path).Length -eq 0)) { throw ('Extract the full ZIP. Missing or empty file: ' + $name) }" ^
  "  }" ^
  "  if (!$dst) {" ^
  "    Add-Type -AssemblyName System.Windows.Forms;" ^
  "    $picker = New-Object System.Windows.Forms.FolderBrowserDialog;" ^
  "    $picker.Description = 'Select the Minecraft game folder containing options.txt (not mods or saves).';" ^
  "    $picker.ShowNewFolderButton = $false;" ^
  "    if ($picker.ShowDialog() -ne 'OK') { Write-Host 'Cancelled.'; exit 1 }" ^
  "    $dst = $picker.SelectedPath;" ^
  "  }" ^
  "  $dst = [IO.Path]::GetFullPath($dst); Write-Host ('Game folder: ' + $dst);" ^
  "  if (![IO.File]::Exists([IO.Path]::Combine($dst, 'options.txt'))) { throw 'No options.txt. Start the Fabric instance once, quit, then select its game folder.' }" ^
  "  foreach ($dir in @('mods', 'saves', $world, 'config')) {" ^
  "    $path = [IO.Path]::Combine($dst, $dir);" ^
  "    if (Test-Path -LiteralPath $path) {" ^
  "      if (![IO.Directory]::Exists($path) -or ((Get-Item -LiteralPath $path -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw ('Expected a regular folder: ' + $path) }" ^
  "    }" ^
  "  }" ^
  "  $modDir = [IO.Path]::Combine($dst, 'mods');" ^
  "  if ([IO.Directory]::Exists($modDir)) {" ^
  "    foreach ($jar in (Get-ChildItem -LiteralPath $modDir -Filter '*.jar' -File -Force)) {" ^
  "      if ($mods -notcontains $jar.Name) { throw ('Use a clean Fabric instance. Another mod was found: ' + $jar.Name) }" ^
  "    }" ^
  "  }" ^
  "  $keep = [IO.Directory]::Exists([IO.Path]::Combine($dst, $world));" ^
  "  if ($keep) {" ^
  "    if (![IO.File]::Exists([IO.Path]::Combine($dst, $marker)) -or ![IO.File]::Exists([IO.Path]::Combine($dst, $level))) { throw 'Existing saves\Arc3 is unrecognized or incomplete. Use a fresh instance.' }" ^
  "    Write-Host 'Keeping your existing Arc3 world.';" ^
  "  }" ^
  "  $plan = @();" ^
  "  foreach ($name in $files) {" ^
  "    if ($keep -and ($name -eq $level -or $name -eq $marker)) { continue }" ^
  "    $from = [IO.Path]::Combine($src, $name); $to = [IO.Path]::Combine($dst, $name);" ^
  "    if (Test-Path -LiteralPath $to) {" ^
  "      if (![IO.File]::Exists($to) -or (Get-FileHash -LiteralPath $from).Hash -ne (Get-FileHash -LiteralPath $to).Hash) { throw ('Different file already exists. Use a fresh instance: ' + $name) }" ^
  "    } else { $plan += $name }" ^
  "  }" ^
  "  foreach ($name in $plan) {" ^
  "    $to = [IO.Path]::Combine($dst, $name);" ^
  "    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to));" ^
  "    [IO.File]::Copy([IO.Path]::Combine($src, $name), $to, $false); Write-Host ('Added ' + $name);" ^
  "  }" ^
  "  Write-Host 'Done. Launch this Fabric instance. Press Enter to challenge, B for demo.'; exit 0;" ^
  "} catch { Write-Host ('Stopped: ' + $_.Exception.Message); Write-Host 'No existing files were overwritten. See README.txt.'; exit 1 }"
set "ARC3_RESULT=%errorlevel%"
echo.
pause
exit /b %ARC3_RESULT%
