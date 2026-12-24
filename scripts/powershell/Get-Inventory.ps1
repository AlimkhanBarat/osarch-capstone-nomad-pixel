#Requires -Version 5.1
<#
.SYNOPSIS
    Collects CPU, RAM, disk and OS of every machine into one CSV file.
.DESCRIPTION
    This Windows PC is read through CIM, each Linux server over SSH.
    A machine that does not answer still gets a row, with status UNREACHABLE,
    so a missing computer is visible in the report.
    The script only reads. It needs no administrator rights and no sudo.
.EXAMPLE
    .\Get-Inventory.ps1 -OutFile ..\..\evidence\inventory.csv
#>
param(
    [string[]]$LinuxServers = @('barat@srv-npg01'),
    [string]$OutFile = 'inventory.csv'
)

$ErrorActionPreference = 'Stop'
$sshOptions = '-o', 'BatchMode=yes', '-o', 'ConnectTimeout=5'
$now = Get-Date -Format 'yyyy-MM-dd HH:mm'

# Both nodes use these functions, so the columns always look the same.
# The quotes turn the number into text with a dot (15.6), also on a PC with
# Russian settings, where a plain number would be saved as 15,6.
function Format-GB($Bytes) { "$([math]::Round($Bytes / 1GB, 1))" }

function Format-Disk($Name, $FreeBytes, $SizeBytes) {
    "$Name $(Format-GB $FreeBytes) GB free of $(Format-GB $SizeBytes) GB"
}

# --- Windows node -------------------------------------------------------------
function Get-WindowsRow {
    $computer = Get-CimInstance Win32_ComputerSystem
    $os       = Get-CimInstance Win32_OperatingSystem
    $cpu      = Get-CimInstance Win32_Processor | Select-Object -First 1
    # DriveType 3 = local fixed disk (no DVD, no network drives like Z:).
    $disks    = Get-CimInstance Win32_LogicalDisk -Filter 'DriveType = 3' |
        ForEach-Object { Format-Disk $_.DeviceID $_.FreeSpace $_.Size }

    [pscustomobject]@{
        Computer  = $computer.Name
        OS        = "$($os.Caption) $($os.Version)"
        CPU       = $cpu.Name.Trim()
        Cores     = $computer.NumberOfLogicalProcessors
        RAM_GB    = Format-GB $computer.TotalPhysicalMemory
        Disks     = $disks -join '; '
        Status    = 'OK'
        Collected = $now
    }
}

# --- Linux node ---------------------------------------------------------------
# Each command prints exactly one line, in this order. df is last, because it
# prints one line per disk. echo $(...) prints an empty line if grep finds nothing.
# grep ^/dev/ keeps real disks only; squashfs is how Ubuntu mounts snap packages.
$linuxCommands = @(
    'hostname'
    '. /etc/os-release; echo $PRETTY_NAME'
    'echo $(grep -m1 ''model name'' /proc/cpuinfo | cut -d: -f2)'
    'nproc'
    'grep MemTotal /proc/meminfo'
    'df -B1 -x squashfs --output=source,target,avail,size | grep ^/dev/'
) -join '; '

function Get-LinuxRow($Server) {
    # One SSH connection runs all the commands; $lines is an array of lines.
    $lines = @(ssh $sshOptions $Server $linuxCommands)
    if ($LASTEXITCODE -ne 0 -or $lines.Count -lt 6) {
        Write-Warning "$Server did not answer."
        return [pscustomobject]@{
            Computer = $Server; OS = ''; CPU = ''; Cores = ''; RAM_GB = ''
            Disks = ''; Status = 'UNREACHABLE'; Collected = $now
        }
    }

    # A df line looks like: /dev/sdb1  /srv/assets  52000000000  53000000000
    $disks = $lines | Select-Object -Skip 5 | ForEach-Object {
        $device, $target, $free, $size = $_.Trim() -split '\s+'
        Format-Disk $target $free $size
    }
    # MemTotal is in kB; -replace '\D' removes everything except the digits.
    $ramKB = [double]($lines[4] -replace '\D')

    [pscustomobject]@{
        Computer  = $lines[0]
        OS        = $lines[1]
        CPU       = $lines[2]
        Cores     = $lines[3]
        RAM_GB    = Format-GB ($ramKB * 1KB)
        Disks     = $disks -join '; '
        Status    = 'OK'
        Collected = $now
    }
}

# --- One report ---------------------------------------------------------------
$rows = @(Get-WindowsRow)
foreach ($server in $LinuxServers) { $rows += Get-LinuxRow $server }

$rows | Export-Csv -Path $OutFile -NoTypeInformation -Encoding UTF8
$rows | Format-List
Write-Host "Saved $($rows.Count) machines to $OutFile"
