#Requires -Version 5.1
<#
.SYNOPSIS
    sshh - Quick SSH connection manager for Windows PowerShell
.DESCRIPTION
    A simple SSH connection manager that reads hosts from ~/.sshh
.LINK
    https://github.com/tekierz/sshh
#>

$Version = "1.0.0"
$ConfigFile = if ($env:SSHH_CONFIG) { $env:SSHH_CONFIG } else { "$HOME\.sshh" }

function Write-Color {
    param([string]$Text, [string]$Color = "White")
    Write-Host $Text -ForegroundColor $Color -NoNewline
}

function Get-Hosts {
    $hosts = @()
    if (Test-Path $ConfigFile) {
        Get-Content $ConfigFile | ForEach-Object {
            $line = $_.Trim()
            if ($line -and -not $line.StartsWith("#")) {
                $parts = $line -split '\|' | ForEach-Object { $_.Trim() }
                if ($parts.Count -ge 2) {
                    $hosts += @{
                        Name = $parts[0]
                        Connection = $parts[1]
                        Port = if ($parts[2]) { $parts[2] } else { "22" }
                        Identity = if ($parts[3]) { $parts[3] } else { "" }
                    }
                }
            }
        }
    }
    return $hosts
}

function Show-Menu {
    $hosts = Get-Hosts

    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Magenta
    Write-Host "  SSH Quick Connect                              v$Version" -ForegroundColor Magenta
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Magenta
    Write-Host ""

    for ($i = 0; $i -lt $hosts.Count; $i++) {
        $num = $i + 1
        $h = $hosts[$i]
        $portDisplay = if ($h.Port -ne "22") { " :$($h.Port)" } else { "" }
        $keyDisplay = if ($h.Identity) { " [key]" } else { "" }

        Write-Color "  "
        Write-Color ("{0,2}" -f $num) Yellow
        Write-Color "  "
        Write-Color ("{0,-22}" -f $h.Name) Cyan
        Write-Color " $($h.Connection)" Green
        Write-Color "$portDisplay" DarkGray
        Write-Color "$keyDisplay" DarkGray
        Write-Host ""
    }

    Write-Host ""
    Write-Host "   q  Quit" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Magenta

    return $hosts
}

function Connect-Host {
    param([int]$Index)

    $hosts = Get-Hosts
    if ($Index -lt 0 -or $Index -ge $hosts.Count) {
        Write-Host "✗ Invalid selection" -ForegroundColor Red
        return
    }

    $h = $hosts[$Index]
    Write-Host "▶ Connecting to " -NoNewline -ForegroundColor Green
    Write-Host $h.Name -ForegroundColor Cyan
    Write-Host ""

    $sshArgs = @()
    if ($h.Port -ne "22") { $sshArgs += @("-p", $h.Port) }
    if ($h.Identity) { $sshArgs += @("-i", $h.Identity) }
    $sshArgs += $h.Connection

    & ssh @sshArgs
}

function New-ConfigFile {
    @"
# SSH Quick Connect Configuration
# ================================
# Format: Name | user@host | port | identity_file
# (port and identity_file are optional)
#
# Examples:
# Work Server | admin@192.168.1.100
# Home NAS | user@nas.local | 2222
# AWS Instance | ubuntu@ec2-xx-xx.compute.amazonaws.com | 22 | ~/.ssh/aws_key.pem

"@ | Set-Content $ConfigFile
    Write-Host "✓ Created config file: $ConfigFile" -ForegroundColor Green
}

function Add-SshHost {
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][string]$Connection,
        [string]$Port = "22",
        [string]$Identity = ""
    )

    if (-not (Test-Path $ConfigFile)) { New-ConfigFile }

    $entry = if ($Identity) { "$Name | $Connection | $Port | $Identity" } else { "$Name | $Connection | $Port" }
    Add-Content $ConfigFile $entry

    Write-Color "✓ " Green
    Write-Host "Added: " -NoNewline
    Write-Color $Name Cyan
    Write-Host " → " -NoNewline
    Write-Host $Connection -ForegroundColor Green
}

function Show-Help {
    Write-Host @"

sshh - Quick SSH connection manager v$Version

USAGE
    sshh [command] [args]

COMMANDS
    (none)          Show interactive menu
    <number>        Connect directly to host by number
    list            List all configured hosts
    edit            Edit config file in default editor
    add             Add a new host
    remove <n>      Remove a host by number
    config          Show config file path
    version         Show version
    help            Show this help

EXAMPLES
    sshh                          # Show menu
    sshh 1                        # Connect to first host
    sshh add "My Server" "user@host.com"
    sshh add "AWS" "ubuntu@aws.com" 22 "~/.ssh/key.pem"
    sshh remove 3                 # Remove third host

CONFIG
    File: $ConfigFile

"@
}

# Main
$command = $args[0]

switch -Regex ($command) {
    '^$' {
        $hosts = Show-Menu
        if ($hosts.Count -eq 0) {
            Write-Host "! No hosts configured. Run 'sshh add' or 'sshh edit'" -ForegroundColor Yellow
            exit 1
        }
        $choice = Read-Host "Select [1-$($hosts.Count)]"
        if ($choice -eq 'q' -or $choice -eq '') { exit 0 }
        if ($choice -match '^\d+$') {
            Connect-Host -Index ([int]$choice - 1)
        }
    }
    '^\d+$' {
        Connect-Host -Index ([int]$command - 1)
    }
    '^(list|-l)$' {
        Show-Menu | Out-Null
    }
    '^(edit|-e)$' {
        if (-not (Test-Path $ConfigFile)) { New-ConfigFile }
        Start-Process notepad $ConfigFile
    }
    '^add$' {
        if ($args.Count -lt 3) {
            Write-Host "Usage: sshh add `"Name`" `"user@host`" [port] [identity]"
            exit 1
        }
        Add-SshHost -Name $args[1] -Connection $args[2] -Port ($args[3] ?? "22") -Identity ($args[4] ?? "")
    }
    '^(remove|rm)$' {
        Write-Host "Remove not yet implemented in PowerShell version"
    }
    '^config$' {
        Write-Host $ConfigFile
    }
    '^(version|-v)$' {
        Write-Host "sshh version $Version"
    }
    '^(help|-h|--help)$' {
        Show-Help
    }
    default {
        Write-Host "✗ Unknown command: $command" -ForegroundColor Red
        Write-Host "Run 'sshh help' for usage"
    }
}
