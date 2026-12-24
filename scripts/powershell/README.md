# PowerShell scripts (Windows node)

| Script | What it does | Rights |
|---|---|---|
| [New-Employee.ps1](New-Employee.ps1) | Creates one employee on both nodes: account, groups, folder | Administrator |
| [Get-Inventory.ps1](Get-Inventory.ps1) | Writes CPU, RAM, disk and OS of every machine to one CSV | Normal user |

Both run in Windows PowerShell 5.1, which is part of Windows 11. They reach the Linux node
over SSH, so nothing extra is installed on Windows.

## Before the first run

Do this on WIN-NPG01, in the Windows account that will run the scripts.

1. The name `srv-npg01` works: `ping srv-npg01`. If it does not, add
   `192.168.165.129 srv-npg01` to `C:\Windows\System32\drivers\etc\hosts`.
2. The SSH key works: `ssh barat@srv-npg01 hostname` prints `srv-npg01` and asks for no
   password. Answer `yes` to the host key question the first time.
3. The bash onboarding script is on the server: `ssh barat@srv-npg01 "ls -l /usr/local/sbin/onboard.sh"`.
4. Scripts may run in this window: `Set-ExecutionPolicy -Scope Process Bypass`.

## Create an employee

Open PowerShell as administrator in this folder:

```powershell
.\New-Employee.ps1 -Username aruzhan -FullName "Aruzhan K." -Department art
```

| Department | Who | Groups (same names on both nodes) |
|---|---|---|
| `art` | artists | npg-staff, npg-art |
| `dev` | programmers, testers | npg-staff, npg-dev |
| `producer` | producer | npg-staff, npg-art, npg-dev |

The username is 2 to 20 lower-case English letters and digits and starts with a letter.
The private work folder is `C:\NomadPixel\<username>`: only the employee, administrators
and SYSTEM can open it.

**Running it twice** is safe. Existing accounts, groups and folders are kept, and the
password is not changed. The script does not move a person to another department: it adds
the new groups but does not remove the old ones.

**If it fails:** the Linux node is done first, so when the server is down nothing changes
on Windows. Fix the problem and run the same command with the same password again.

Check by hand:

```powershell
Get-LocalUser aruzhan
Get-LocalGroupMember npg-art
icacls C:\NomadPixel\aruzhan
ssh barat@srv-npg01 "id aruzhan"
```

## Inventory

```powershell
.\Get-Inventory.ps1 -OutFile ..\..\evidence\inventory.csv
```

One row per machine: computer, OS, CPU, cores, RAM, disks (free and total), status, date.
A machine that does not answer gets the status `UNREACHABLE`. More servers can be added:
`-LinuxServers barat@srv-npg01, barat@srv-npg02`. Of the Windows PCs, the script reads only
the one it runs on.
