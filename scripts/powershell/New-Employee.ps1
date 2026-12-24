#Requires -Version 5.1
#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Creates one employee on both nodes: srv-npg01 (Linux) and this Windows PC.
.DESCRIPTION
    Step 1 runs the bash onboarding script on the server over SSH.
    Step 2 creates the Windows account, groups and private work folder.
    Step 3 reads the account back from both nodes.
    Running it again for the same employee is safe: what exists is kept.
.EXAMPLE
    .\New-Employee.ps1 -Username aruzhan -FullName "Aruzhan K." -Department art
#>
param(
    # (?-i) makes the check case-sensitive: Linux user names are lower case.
    # Windows allows 20 characters at most. No spaces or symbols, because the
    # name becomes part of a command on the server.
    [Parameter(Mandatory)]
    [ValidatePattern('(?-i)^[a-z][a-z0-9]{1,19}$')]
    [string]$Username,

    [Parameter(Mandatory)]
    [string]$FullName,

    [Parameter(Mandatory)]
    [ValidateSet('art', 'dev', 'producer')]
    [string]$Department,

    [string]$Server = 'barat@srv-npg01',
    [string]$RemoteScript = '/usr/local/sbin/onboard.sh',
    [string]$WorkRoot = 'C:\NomadPixel'
)

# Stop at the first error instead of continuing with a half-made employee.
$ErrorActionPreference = 'Stop'

# BatchMode: fail instead of asking for a password if the SSH key does not work.
$sshOptions = '-o', 'BatchMode=yes', '-o', 'ConnectTimeout=5'

# Same group names as on the server.
$groupsByDepartment = @{
    art      = 'npg-staff', 'npg-art'
    dev      = 'npg-staff', 'npg-dev'
    producer = 'npg-staff', 'npg-art', 'npg-dev'
}
$groups = $groupsByDepartment[$Department]

# --- Password -----------------------------------------------------------------
# The same password goes to Windows and Samba, so the share opens without
# a second login. Accounts that already exist keep their old password.
$password = Read-Host "Password for $Username (ignored if the account exists)" -AsSecureString
$repeat   = Read-Host 'Repeat the password' -AsSecureString
$plain       = [Net.NetworkCredential]::new('', $password).Password
$plainRepeat = [Net.NetworkCredential]::new('', $repeat).Password

if ($plain -cne $plainRepeat) { throw 'The two passwords are different.' }
# Only plain keyboard characters: others can change on the way to Linux.
if ($plain -notmatch '^[\x21-\x7E]{8,}$') {
    throw 'Use at least 8 characters: English letters, digits and symbols, no spaces.'
}

# --- Step 1: Linux node -------------------------------------------------------
# Linux goes first: if the server is down, we stop before changing Windows.
# The password goes through stdin, so it is not visible in the process list.
# tr keeps only printable characters and line feeds (Windows adds a \r).
Write-Host "[1/3] Linux node ($Server)"
$remoteCommand = "tr -cd '\041-\176\n' | sudo -n $RemoteScript $Username $Department"
$plain | ssh $sshOptions $Server $remoteCommand
if ($LASTEXITCODE -ne 0) {
    throw "The Linux step failed (exit code $LASTEXITCODE). Nothing was changed on Windows."
}

# --- Step 2: Windows node -----------------------------------------------------
Write-Host "[2/3] Windows node ($env:COMPUTERNAME)"

foreach ($group in $groups) {
    if (Get-LocalGroup -Name $group -ErrorAction SilentlyContinue) {
        Write-Host "  group $group already exists"
    } else {
        New-LocalGroup -Name $group -Description 'Nomad Pixel team group' | Out-Null
        Write-Host "  group $group created"
    }
}

if (Get-LocalUser -Name $Username -ErrorAction SilentlyContinue) {
    Write-Host "  account $Username already exists, password not changed"
} else {
    # If only the Windows password expired, it would stop matching Samba.
    New-LocalUser -Name $Username -FullName $FullName -Password $password -PasswordNeverExpires | Out-Null
    Write-Host "  account $Username created"
}

# The built-in Users group lets the employee sign in. Its name depends on the
# Windows language, its SID (S-1-5-32-545) does not.
$usersGroup = (Get-LocalGroup -SID 'S-1-5-32-545').Name
foreach ($group in @($usersGroup) + $groups) {
    try {
        Add-LocalGroupMember -Name $group -Member $Username
        Write-Host "  $Username added to $group"
    } catch [Microsoft.PowerShell.Commands.MemberExistsException] {
        Write-Host "  $Username is already in $group"
    }
}

# Private work folder. -Force: no error if the folder is already there.
$folder = Join-Path $WorkRoot $Username
New-Item -ItemType Directory -Path $folder -Force | Out-Null
# /inheritance:r removes inherited rights, /grant:r sets exactly these rights:
# SYSTEM and Administrators full control (F), the employee modify (M).
# (OI)(CI) applies them to new files and subfolders too.
icacls $folder /inheritance:r /grant:r '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F' "$env:COMPUTERNAME\${Username}:(OI)(CI)M" | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Could not set the permissions on $folder." }
Write-Host "  folder $folder ready"

# --- Step 3: check both nodes -------------------------------------------------
Write-Host '[3/3] Check'
$linuxId = ssh $sshOptions $Server "id $Username"
if ($LASTEXITCODE -ne 0) { throw "$Username was not found on the Linux node." }
$windowsUser = Get-LocalUser -Name $Username
Write-Host "  Linux:   $linuxId"
Write-Host "  Windows: $($windowsUser.Name) ($($windowsUser.FullName)), enabled: $($windowsUser.Enabled)"
Write-Host "Done: $Username exists on both nodes."
