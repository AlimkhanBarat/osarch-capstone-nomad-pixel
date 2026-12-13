# Architecture

## Lab diagram

```
   Windows PC with VMware Workstation Pro

   +------------- VMware NAT network VMnet8, 192.168.165.0/24 --------------+
   |                                                                         |
   |  +------------------------+   SMB tcp/445   +-------------------------+ |
   |  | WIN-NPG01              |---------------->| srv-npg01               | |
   |  | Windows 11 (host)      |   SSH tcp/22    | Ubuntu Server 24.04 VM  | |
   |  | 192.168.165.1          |---------------->| 192.168.165.129         | |
   |  | (VMnet8 adapter)       |                 | sda  system disk  /     | |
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
| srv-npg01 | File server for big art files, runs the nightly clean-up job | Ubuntu Server 24.04 (VM) | 192.168.165.129 |
| WIN-NPG01 | Workstation of an artist or programmer, maps the share | Windows 11 (VMware host) | 192.168.165.1 (VMnet8 adapter) |
| VMware NAT gateway | Routing and DNS to the Internet | built into VMware | 192.168.165.2 |

## Addresses and services

| Address | Node | Services, ports | Who may connect |
|---------|------|-----------------|-----------------|
| 192.168.165.2 | VMware NAT gateway | routing, DNS | - |
| 192.168.165.129 | srv-npg01 | SSH 22, SMB 445 | 192.168.165.0/24 only (ufw) |
| 192.168.165.1 | WIN-NPG01 | ICMP echo (ping) allowed for the lab subnet | 192.168.165.0/24 |

The network is VMware NAT (VMnet8). The server gets its address from the VMware DHCP
service. The address must not change, because Windows maps the share by this address,
so it will be fixed (static IP in netplan, or a DHCP reservation in VMware). Windows
resolves the name `srv-npg01` with an entry in its hosts file.

## Share layout on srv-npg01 (planned)

| Path | Owner:group | Mode | Who |
|------|-------------|------|-----|
| `/srv/assets` (data disk sdb) | root:npg-staff | 2770 | all 12 employees |
| `/srv/assets/art` | root:npg-art | 2770 | artists (setgid keeps the group on new files) |
| `/srv/assets/builds` | root:npg-dev | 2770 | programmers and testers |
| `/srv/assets/builds/cache`, `/srv/assets/tmp` | root:npg-dev | 2770 | cleaned every night by the clean-up job |
| `/srv/backup` (backup disk sdc) | root:root | 0700 | nobody over the network |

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
- **NAT network.** Both nodes reach each other, and the server reaches the Internet
  for package updates without extra setup.

## Lab vs. real office

| Lab | Real office |
|-----|-------------|
| VMware NAT gateway 192.168.165.2 | Office router, same subnet plan |
| One Windows host plays all workstations | 12 PCs of programmers, artists, testers, producer |
| Virtual disks sdb and sdc | Physical disks in the server |
| Ubuntu VM on a laptop | Dedicated server machine |
