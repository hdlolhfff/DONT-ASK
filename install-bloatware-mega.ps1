<#
.SYNOPSIS
    Ultimate Bloatware Mega Deluxe v3.1 (Windows)
.DESCRIPTION
    Installs a very large app set via winget + Chocolatey.
    Supports modular install categories, Install Everything, optional Chaos Mode,
    optional dry-run mode, and end-of-run success/failure summaries.
.NOTES
    Run PowerShell as Administrator in a VM/disposable environment.
#>

param(
    [switch]$All,
    [switch]$Chaos,
    [switch]$DryRun
)

function Test-CommandExists {
    param([Parameter(Mandatory=$true)][string]$Command)
    return $null -ne (Get-Command $Command -ErrorAction SilentlyContinue)
}

function Get-UniqueList {
    param([array]$Items)
    return $Items | Select-Object -Unique
}

if (-not (Test-CommandExists -Command "winget")) {
    Write-Host "winget is missing. Run .\install-choco-winget.ps1 first." -ForegroundColor Red
    exit 1
}

if (-not (Test-CommandExists -Command "choco")) {
    Write-Host "Chocolatey is missing. Run .\install-choco-winget.ps1 first." -ForegroundColor Red
    exit 1
}

Write-Host "Welcome to Ultimate Bloatware Mega Deluxe v3.1!" -ForegroundColor Cyan

# Streaming & Media
$streamingWinget = @(
    "Spotify.Spotify","Netflix.Netflix","Disney.DisneyPlus","Amazon.PrimeVideo","Hulu.Hulu",
    "Apple.AppleTV","Plex.Plex","Kodi.Kodi","ParamountPlus.ParamountPlus","Crunchyroll.Crunchyroll"
)
$streamingChoco = @("vlc","mpv","audacity","handbrake","potplayer","obs-studio")

# Social & Communication
$socialWinget = @(
    "Microsoft.MicrosoftTeams","Zoom.Zoom","Skype.Skype","Telegram.TelegramDesktop",
    "Discord.Discord","SlackTechnologies.Slack"
)
$socialChoco = @("whatsapp","signal","element-desktop","teamviewer")

# Utilities & Productivity
$utilityWinget = @(
    "Google.Chrome","Mozilla.Firefox","Brave.Brave","Opera.Opera","Microsoft.VisualStudioCode",
    "Notepad++.Notepad++","Git.Git","Python.Python.3.12","7zip.7zip","Postman.Postman",
    "VideoLAN.VLC","WinRAR.WinRAR","Docker.DockerDesktop"
)
$utilityChoco = @("nodejs-lts","everything","powertoys","gimp","blender","paint.net","flux")

# Security
$securityWinget = @("McAfee.Livesafe","Norton.NortonSecurity","Malwarebytes.Malwarebytes","Bitwarden.Bitwarden")
$securityChoco = @("avastfreeantivirus","avgantivirusfree","kaspersky-security-cloud-free")

# OEM
$oemWinget = @(
    "Dell.DellSupportAssist","HP.HPSupportAssistant","Lenovo.LenovoVantage","ASUS.ArmouryCrate",
    "Acer.AcerCareCenter","MSI.DragonCenter","Razer.RazerSynapse"
)
$oemChoco = @()

# Gamer Extras
$gamerWinget = @("Valve.Steam","EpicGames.EpicGamesLauncher","GOG.Galaxy","Discord.Discord")
$gamerChoco = @("geforce-experience","origin")

# Fun / Chaos
$funWinget = @("Microsoft.Minesweeper","Microsoft.SolitaireCollection","King.CandyCrushSaga","Rainmeter.Rainmeter")
$funChoco = @("cmatrix","cowsay","desktop-goose","clippy")

$installFailures = @()
$launchFailures = @()

function Install-WingetApps {
    param([array]$Apps)
    foreach ($App in $Apps) {
        Write-Host "Installing $App via winget..." -ForegroundColor Green
        if ($DryRun) { continue }
        & winget install --id="$App" --accept-source-agreements --accept-package-agreements -h
        if ($LASTEXITCODE -ne 0) {
            $script:installFailures += "winget:$App"
            Write-Host "Failed: $App (winget)" -ForegroundColor DarkYellow
        }
    }
}

function Install-ChocoApps {
    param([array]$Apps)
    foreach ($App in $Apps) {
        Write-Host "Installing $App via Chocolatey..." -ForegroundColor Green
        if ($DryRun) { continue }
        & choco install $App -y
        if ($LASTEXITCODE -ne 0) {
            $script:installFailures += "choco:$App"
            Write-Host "Failed: $App (choco)" -ForegroundColor DarkYellow
        }
    }
}

function Launch-Apps {
    param([array]$Apps)
    foreach ($App in $Apps) {
        try {
            Write-Host "Launching $App..." -ForegroundColor Yellow
            if ($DryRun) { continue }
            Start-Process $App -ErrorAction Stop
        }
        catch {
            $script:launchFailures += $App
            Write-Host "Could not launch $App automatically." -ForegroundColor DarkYellow
        }
    }
}

$wingetSelection = @()
$chocoSelection = @()

if ($All) {
    $choice = "8"
} else {
    Write-Host "Choose installation mode:" -ForegroundColor Yellow
    Write-Host "1. Streaming & Media"
    Write-Host "2. Social Media & Communication"
    Write-Host "3. Utilities & Productivity"
    Write-Host "4. Antivirus / Security Trials"
    Write-Host "5. OEM / Vendor Tools"
    Write-Host "6. Gamer Extras"
    Write-Host "7. Fun / Chaos Apps"
    Write-Host "8. Install Everything"
    $choice = Read-Host "Enter the number of your choice"
}

switch ($choice) {
    "1" { $wingetSelection = $streamingWinget; $chocoSelection = $streamingChoco }
    "2" { $wingetSelection = $socialWinget; $chocoSelection = $socialChoco }
    "3" { $wingetSelection = $utilityWinget; $chocoSelection = $utilityChoco }
    "4" { $wingetSelection = $securityWinget; $chocoSelection = $securityChoco }
    "5" { $wingetSelection = $oemWinget; $chocoSelection = $oemChoco }
    "6" { $wingetSelection = $gamerWinget; $chocoSelection = $gamerChoco }
    "7" { $wingetSelection = $funWinget; $chocoSelection = $funChoco }
    "8" {
        $wingetSelection = $streamingWinget + $socialWinget + $utilityWinget + $securityWinget + $oemWinget + $gamerWinget + $funWinget
        $chocoSelection = $streamingChoco + $socialChoco + $utilityChoco + $securityChoco + $oemChoco + $gamerChoco + $funChoco
    }
    default {
        Write-Host "Invalid choice, exiting..." -ForegroundColor Red
        exit 1
    }
}

$wingetSelection = Get-UniqueList -Items $wingetSelection
$chocoSelection = Get-UniqueList -Items $chocoSelection

Write-Host ("`nAbout to install {0} winget apps and {1} choco apps." -f $wingetSelection.Count, $chocoSelection.Count) -ForegroundColor Cyan
if ($DryRun) {
    Write-Host "Dry-run enabled: commands will be printed but not executed." -ForegroundColor Cyan
}

Install-WingetApps $wingetSelection
Install-ChocoApps $chocoSelection

$runChaos = $Chaos
if (-not $Chaos -and -not $DryRun) {
    $chaosAnswer = Read-Host "Enable Chaos Mode and attempt to launch everything? (y/N)"
    if ($chaosAnswer -match '^[Yy]$') { $runChaos = $true }
}

if ($runChaos) {
    Write-Host "`nLaunching all selected apps for MAXIMUM CHAOS!" -ForegroundColor Magenta
    Launch-Apps $wingetSelection
    Launch-Apps $chocoSelection
}

Write-Host "`nInstall failures: $($installFailures.Count)" -ForegroundColor Cyan
if ($installFailures.Count -gt 0) {
    $installFailures | ForEach-Object { Write-Host "  - $_" -ForegroundColor DarkYellow }
}

Write-Host "Launch failures: $($launchFailures.Count)" -ForegroundColor Cyan
if ($launchFailures.Count -gt 0) {
    ($launchFailures | Select-Object -Unique) | ForEach-Object { Write-Host "  - $_" -ForegroundColor DarkYellow }
}

Write-Host "`nAll selected apps were processed. Reboot recommended!" -ForegroundColor Cyan
