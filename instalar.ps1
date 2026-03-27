$scriptPath = "$env:APPDATA\set-wallpaper.ps1"

$conteudo = @'
$imageUrl  = "https://raw.githubusercontent.com/innova26/wallpaper/main/wallpaper_innova.jpg"
$localPath = "$env:APPDATA\wallpaper_innova.jpg"

Invoke-WebRequest -Uri $imageUrl -OutFile $localPath -UseBasicParsing

Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name Wallpaper      -Value $localPath
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name WallpaperStyle -Value "10"
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name TileWallpaper  -Value "0"

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class Wallpaper {
    [DllImport("user32.dll", CharSet=CharSet.Auto)]
    public static extern int SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);
}
"@
[Wallpaper]::SystemParametersInfo(20, 0, $localPath, 3)
'@

$conteudo | Out-File -FilePath $scriptPath -Encoding UTF8 -Force

$action  = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-WindowStyle Hidden -ExecutionPolicy Bypass -File `"$scriptPath`""
$trigger = New-ScheduledTaskTrigger -AtLogOn
Register-ScheduledTask -TaskName "AplicarWallpaper" -Action $action -Trigger $trigger -RunLevel Highest -Force | Out-Null

& powershell.exe -ExecutionPolicy Bypass -File $scriptPath

Write-Host "Instalacao concluida! Wallpaper aplicado."
