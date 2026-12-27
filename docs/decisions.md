# Decisions

## Decision 1: Lab network type

**Date:** 2026-12-13

**Considered:**
- *Bridged*: the VMs join the real network (university Wi-Fi or home router). Addresses
  depend on that network, university Wi-Fi often blocks connections between devices,
  and our file server would be visible to strangers.
- *Host-only*: the VMs see each other and the host, but have no Internet, so no apt or
  Windows updates without a second network adapter.
- *NAT (VMware VMnet8)*: a private subnet for the VMs, with Internet through the host.

**Chose:** VMware NAT network VMnet8, 192.168.165.0/24. Ubuntu server srv-npg01 at
192.168.165.129 (will be made static in netplan), Windows workstation WIN-NPG01 at
192.168.165.130 (DHCP). Gateway 192.168.165.2. The admin connects to the server by SSH
from the host.

**Why:** It is the only option that gives VM-to-VM traffic and Internet for updates at
the same time, with no extra setup. It does not depend on the Wi-Fi we are connected to,
so the lab works the same at home and at the university. It also matches a real office:
one private subnet behind a router.

**Cost:** 0 KZT. The VMs cannot be reached from another physical machine, which is fine
for a lab. Every team member must set the same VMnet8 subnet (Virtual Network Editor) so
that addresses in the docs and scripts match. 192.168.165.129 is inside the VMware DHCP
range (.128-.254), so in theory DHCP could give it to another VM; with two VMs this risk
is small, and the static setting on the server keeps its address fixed.

## Decision 2: Where the big files live

**Date:** 2026-12-13

**Considered:**
- *Keep copying files between PCs* (today's situation): no cost, but there is no single
  latest version and every PC disk fills up.
- *Cloud storage* (Google Drive, OneDrive): no server to run, but art files are many GB,
  upload and download over the office Internet is slow, and it is a monthly fee in
  foreign currency.
- *Windows PC sharing a folder*: easy for Windows users, but a normal Windows 11 PC
  allows only about 20 incoming connections, needs a Windows licence, and the PC must
  stay on all the time.
- *Linux file server with Samba*: one server with a big data disk, shared over SMB.

**Chose:** Samba on the Ubuntu server srv-npg01. Share `assets` = `/srv/assets` on a
separate data disk (sdb). Folders per team (`art`, `builds`) with Linux groups and setgid
(mode 2770). Windows maps it as drive `Z:`.

**Why:** Samba uses SMB, the protocol Windows already uses for shared folders, so
employees open `Z:` like a normal disk and need no extra software. Files move at local
network speed, which matters for large art files. Ubuntu Server costs nothing and has no
connection limit. A separate data disk means a full share cannot stop the system disk.
Group folders give each team access only to its own files.

**Cost:** 0 KZT for software; server hardware price will be in hardware-standard.md
(Milestone 2). Someone must maintain the server: user accounts, updates, disk space.
The server is a single point of failure, which is why decision 3 adds backup.

## Decision 3: Backup of the file server (gap in the client's request)

**Date:** 2026-12-13

**Gap:** The client asked for one place for big files and a nightly clean-up, but did not
mention backup. Once all files live on one server, one disk failure or one wrong delete
would lose the whole studio's work.

**Considered:**
- *No backup* (what the client asked for): free, but one failure loses everything.
- *Backup to the same disk*: free, but a disk failure destroys the files and the copies.
- *Cloud backup*: offsite, but slow for many GB of art files and a monthly fee.
- *Separate backup disk in the server*: survives a data-disk failure and accidental
  deletes; does not survive theft or fire.

**Chose:** A third disk (sdc) mounted at `/srv/backup`, not shared over the network. A
nightly job makes a compressed copy of `/srv/assets` (except build caches and temp files)
and keeps the newest 7 copies. Once a week the producer copies the newest copy to an
external USB disk kept outside the office.

**Why:** Covers the most likely failures (deleted file, failed disk) at low cost. Build
caches are excluded because they can be rebuilt and are deleted every night anyway. The
weekly USB copy covers theft or fire. The backup folder is not shared, so a user on
Windows cannot delete the backups by mistake.

**Cost:** Price of one extra disk and one USB disk (in hardware-standard.md, Milestone 2).
About 5 minutes a week of the producer's time. The backup disk must be at least as big as
the data disk.

## Decision 4: How the Windows script gets access to the server

**Date:** 2026-12-25

**Problem:** One command on Windows must create the employee on both nodes. The
PowerShell script starts the bash script on srv-npg01 over SSH, and the bash script needs
root rights. Nobody is there to type the SSH password and the sudo password.

**Considered:**
- *Type both passwords every time*: nothing to set up, but the script cannot run as one
  command.
- *Save the password in the script*: easy, but everyone who can read the repository would
  see it.
- *SSH login as root with a key*: no sudo needed, but a stolen key gives full control of
  the server.
- *SSH key for a normal user and a sudo rule for one script*: a few more steps to set up,
  but the rights are limited.

**Chose:** An ed25519 SSH key on WIN-NPG01 for the server user `barat`, and one rule in
`/etc/sudoers.d/npg-onboard`:
`barat ALL=(root) NOPASSWD: /opt/npg/new-npg-user.sh`

**Why:** There was no password in repository. Without the password, sudo would run only this
script; others sudo commands still ask for it. We tested: the script run, and
`sudo -n ls /root` was refused. The script belongs to the root (mode 755), consequently `barat` cannot
change it without the sudo pasword.

**Cost:** 0 KZT. The key has no passphrase, so anyone who gets into the admin's Windows
account can log in to the server as `barat` and create employees. If that happens, we
delete the key from `authorized_keys` on the server.


## Decision 5: Workstation models

**Date:** 2026-12-27

**Considered:**
- *Keep the current PCs*: no cost now, but we do not know what they are, and there is no
  standard for repair or replacement.
- *One powerful PC for all 12*: simplest, but the producer does not need a graphics card.
- *A different PC for each job*: fits each person best, but four models to maintain.
- *Two models*: a Game PC for programmers, artists and testers, an Office PC for the producer.

**Chose:** Two models, see [hardware-standard.md](hardware-standard.md).

**Why:** 11 people work with the game itself and need a graphics card and 32 GB of RAM. Two
models are easy to set up and replace.

**Cost:** 743 700 KZT for a Game PC, 223 887 KZT for the Office PC, plus 97 890 KZT for each
Windows licence.

## Decision 6: Server hardware

**Date:** 2026-12-27

**Considered:**
- *An ordinary desktop PC as the server*: cheaper, but no ECC memory and it is not designed
  to work day and night.
- *A ready-made NAS box*: easy to manage, but our setup and scripts are for Ubuntu.
- *A small tower server*: more expensive, has ECC memory and four disk bays.

**Chose:** Dell PowerEdge T150 with Ubuntu Server, and a UPS.

**Why:** All art files are on this one machine, so reliability matters more than the lowest
price. What we built in the lab works on it in the same way.

**Cost:** 599 950 KZT for the server and 111 020 KZT for the UPS. One server is still a single
point of failure: if it breaks, work stops until it is repaired.

## Decision 7: Disk sizes

**Date:** 2026-12-27

**Considered:**
- *4 TB data and 4 TB backup*: meets "backup at least as big as data" from decision 3, but
  seven full copies fit only if the files are about 0.5 TB.
- *4 TB data and 8 TB backup*: costs more, seven full copies fit up to about 0.9 TB of files.
- *Disks big enough for seven copies of a full 4 TB*: about 28 TB of backup space, too
  expensive for a studio of 12.

**Chose:** 4 TB data disk, 8 TB backup disk, 4 TB external USB disk.

**Why:** Art files often do not compress well, so we count each of the 7 copies at full size.
We assume the studio has less than 0.9 TB of files today.

**Cost:** 129 521 + 217 090 + 98 935 = 445 546 KZT. When the files grow over 0.9 TB, we must
keep fewer copies, buy a bigger backup disk or copy only the changes.
