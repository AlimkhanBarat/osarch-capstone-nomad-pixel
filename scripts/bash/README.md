# Bash scripts (Linux node)

| Script | What it does | Rights |
|---|---|---|
| [new-npg-user.sh](new-npg-user.sh) | Creates one employee on srv-npg01: Linux account, groups, personal folder, Samba account | root (sudo) |

The script is installed on the server as `/opt/npg/new-npg-user.sh` (owner root, mode 755).

## Before the first run

1. The groups exist: `getent group npg-staff npg-art npg-dev` prints three lines.
2. The data disk is mounted: `findmnt /srv/assets`.
3. Samba is running: `systemctl is-active smbd` prints `active`.

## Install

In the folder with the script, on the server:

```bash
sudo mkdir -p /opt/npg
sudo install -m 755 new-npg-user.sh /opt/npg/
```

To let the Windows script run it without a password, add this line with
`sudo visudo -f /etc/sudoers.d/npg-onboard`:

```
barat ALL=(root) NOPASSWD: /opt/npg/new-npg-user.sh
```

Why only this script: see Decision 4 in [decisions.md](../../docs/decisions.md).

## Create an employee

```bash
sudo /opt/npg/new-npg-user.sh aigerim art
```

| Department | Who | Groups |
|---|---|---|
| `art` | artists | npg-staff, npg-art |
| `dev` | programmers, testers | npg-staff, npg-dev |
| `producer` | producer | npg-staff, npg-art, npg-dev |

The login is 2 to 20 small English letters and digits and starts with a letter. The script
asks for a Samba password if the Samba account does not exist yet.

Normally the admin does not run it by hand:
[New-Employee.ps1](../powershell/New-Employee.ps1) starts it from Windows over SSH and
creates the employee on both nodes.

**Running it twice** is safe. The existing account, folder and Samba password are kept. The
script adds missing groups but does not remove old ones.

**If it fails**, it prints `ERROR:` with the reason and stops with exit code 1. Finished
steps are written to `/var/log/npg-onboarding.log`.

Check by hand:

```bash
id aigerim
sudo ls -ld /srv/assets/users/aigerim
sudo pdbedit -L -u aigerim
```

Test results: [onboarding-linux-test.txt](../../evidence/onboarding-linux-test.txt) and
[onboarding-both-nodes-test.txt](../../evidence/onboarding-both-nodes-test.txt).
