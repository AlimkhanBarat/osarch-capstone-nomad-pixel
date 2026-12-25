# Architecture

## Lab diagram

```
   Host laptop (Windows, VMware Workstation Pro)
   ssh from host PowerShell --> 192.168.165.129 (admin access to the server)

   +------------- VMware NAT network VMnet8, 192.168.165.0/24 --------------+
   |                                                                         |
   |  +------------------------+   SMB tcp/445   +-------------------------+ |
   |  | WIN-NPG01              |---------------->| srv-npg01               | |
   |  | Windows 11 VM          |                 | Ubuntu Server 26.04 VM  | |
   |  | 192.168.165.130        |                 | 192.168.165.129         | |
   |  | 2 vCPU, 6 GB, 64 GB    |                 | sda  system disk  /     | |
   |  | Z: = \\srv-npg01\assets|                 | sdb  data  /srv/assets  | |
   |  +------------------------+                 | sdc  backup /srv/backup | |
   |              |                              | smbd, sshd, ufw, cron   | |
   |              |                              | clean-up job 02:00      | |
   |              |                              +-------------------------+ |
   |              |                                           |              |
   |              +--------------------+----------------------+              |
   |                                   v                                     |
   |              VMware NAT gateway 192.168.165.2 --> Internet (updates)    |
   +-------------------------------------------------------------------------+
```

## Machines

| Node | Role | OS | Address |
|------|------|----|---------|
| srv-npg01 | File server for big art files, runs the nightly clean-up job | Ubuntu Server 26.04 (VM) | 192.168.165.129 |
| WIN-NPG01 | Workstation of an artist or programmer, maps the share | Windows 11 (VM) | 192.168.165.130 |
| VMware NAT gateway | Routing and DNS to the Internet | built into VMware | 192.168.165.2 |
| Host laptop | Runs both VMs, admin connects to the server by SSH | Windows, VMware Workstation Pro | 192.168.165.1 (VMnet8 adapter) |

## Addresses and services

| Address | Node | Services, ports | Who may connect |
|---------|------|-----------------|-----------------|
| 192.168.165.2 | VMware NAT gateway | routing, DNS | - |
| 192.168.165.129 | srv-npg01 | SSH 22, SMB 445 | 192.168.165.0/24 only (ufw) |
| 192.168.165.130 | WIN-NPG01 | ICMP echo (ping) allowed for the lab subnet, no other inbound | 192.168.165.0/24 |

Both VMs are in the VMware NAT network (VMnet8). The Windows VM gets its address from the
VMware DHCP service. The server address must not change, because Windows maps the share by
it, so the server has a static IP set in netplan. Windows resolves the name `srv-npg01`
with an entry in its hosts file.

## Share layout on srv-npg01

| Path | Owner:group | Mode | Who |
|------|-------------|------|-----|
| `/srv/assets` (data disk sdb) | root:npg-staff | 3770 | all 12 employees (sticky bit: they cannot delete or rename the team folders) |
| `/srv/assets/art` | root:npg-art | 2770 | artists and the producer (setgid keeps the group on new files) |
| `/srv/assets/builds` | root:npg-dev | 2770 | programmers, testers and the producer |
| `/srv/assets/builds/cache`, `/srv/assets/tmp` | root:npg-dev | 2770 | programmers, testers and the producer; the nightly clean-up job (Milestone 3) will empty them |
| `/srv/assets/users` | root:npg-staff | 2750 | all employees can open it, only root can create folders in it |
| `/srv/assets/users/<login>` | login:npg-staff | 2700 | only that employee; created by the onboarding script |
| `/srv/backup` (backup disk sdc) | root:root | 0700 | nobody over the network |

The Samba share `assets` lets in only members of `npg-staff`. The folder permissions above then
decide which team folder each person can open. Test result:
[share-access-test.txt](../evidence/share-access-test.txt).

New employees are created on the server with
[new-npg-user.sh](../scripts/bash/new-npg-user.sh), installed as `/opt/npg/new-npg-user.sh`
(owner root, mode 755). Test result:
[onboarding-linux-test.txt](../evidence/onboarding-linux-test.txt).

The admin starts onboarding on WIN-NPG01 with
[New-Employee.ps1](../scripts/powershell/New-Employee.ps1). It connects to srv-npg01 as
`barat` with an SSH key and runs the bash script there with `sudo`. The rule in
`/etc/sudoers.d/npg-onboard` allows only this script without a password. Test result:
[onboarding-both-nodes-test.txt](../evidence/onboarding-both-nodes-test.txt).

## Reasoning

- **One Linux file server.** The client copies huge art files between PCs and the PC
  disks fill up. One share on the server gives one place for big files. Samba is used
  because the workstations run Windows and Samba speaks SMB, the Windows file sharing
  protocol.
- **Data on a separate disk.** Art files are large. If they fill the data disk, the
  system disk is not affected and the server keeps working.
- **Nightly clean-up with a report.** A cron job at 02:00 deletes old build caches and
  temporary files and writes a report (what was deleted, how much space was freed).
  02:00 is outside working hours, so nobody is using the files.
- **Backup on a third disk.** The client did not ask for backup, but with all files in
  one place, one disk failure would lose everything. This gap is described in
  decisions.md.
- **Firewall on the server allows only the lab subnet.** SSH and SMB are not reachable
  from outside 192.168.165.0/24.
- **NAT network.** Both VMs reach each other, and the server reaches the Internet for
  package updates without extra setup.

## Lab vs. real office

| Lab | Real office |
|-----|-------------|
| VMware NAT gateway 192.168.165.2 | Office router, same subnet plan |
| One Windows VM plays all workstations | 12 PCs of programmers, artists, testers, producer |
| Virtual disks sdb and sdc | Physical disks in the server |
| Ubuntu VM on a laptop | Dedicated server machine |
