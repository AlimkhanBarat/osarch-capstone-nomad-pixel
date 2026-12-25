#!/usr/bin/env bash
# new-npg-user.sh - create a Nomad Pixel Games employee on srv-npg01
#
# Usage  : sudo ./new-npg-user.sh <login> <art|dev|producer>
# Example: sudo ./new-npg-user.sh aigerim art
#
# Creates the Linux account, adds it to its groups, creates a personal folder
# and a Samba account. Safe to run twice: what already exists is kept.
# The Samba password is asked only when the Samba account does not exist yet.
# Why bash: the server runs Ubuntu, and useradd, chown and smbpasswd are
# native Linux commands, so nothing extra has to be installed.
set -euo pipefail
 
SHARE="/srv/assets"
LOG="/var/log/npg-onboarding.log"
 
log() {
    echo "$(date '+%F %T') $1" | tee -a "$LOG"
}
 
die() {
    echo "ERROR: $1" >&2
    exit 1
}
 
# 1. Check the input
[[ $EUID -eq 0 ]] || die "run with sudo"
[[ $# -eq 2 ]] || die "usage: sudo $0 <login> <art|dev|producer>"
 
user="$1"
dept="$2"
 
[[ "$user" =~ ^[a-z][a-z0-9]{1,19}$ ]] \
    || die "bad login '$user': use 2-20 small letters and digits"
 
case "$dept" in
    art)      groups="npg-staff,npg-art" ;;
    dev)      groups="npg-staff,npg-dev" ;;
    producer) groups="npg-staff,npg-art,npg-dev" ;;
    *)        die "unknown department '$dept': use art, dev or producer" ;;
esac
 
mountpoint -q "$SHARE" || die "$SHARE is not mounted"
 
# 2. Linux account and groups
if ! id "$user" &> /dev/null; then
    useradd -M -s /usr/sbin/nologin -G "$groups" "$user"
    log "created user $user ($groups)"
elif [[ " $(id -nG "$user") " == *" npg-staff "* ]]; then
    usermod -aG "$groups" "$user"
    log "user $user already exists, groups checked"
else
    die "'$user' is a system account, not an employee"
fi
 
# 3. Personal folder
mkdir -p "$SHARE/users/$user"
chown root:npg-staff "$SHARE/users"
chmod 2750 "$SHARE/users"
chown "$user:npg-staff" "$SHARE/users/$user"
chmod 2700 "$SHARE/users/$user"
log "folder $SHARE/users/$user is ready"
 
# 4. Samba account
if pdbedit -u "$user" &> /dev/null; then
    log "Samba account $user already exists, password not changed"
else
    read -rsp "Samba password for $user: " password
    echo
    password="${password%$'\r'}"   # Windows adds this character at the end
    [[ -n "$password" ]] || die "empty password"
    printf '%s\n%s\n' "$password" "$password" | smbpasswd -s -a "$user" > /dev/null
    log "created Samba account $user"
fi
 
log "done: $user"
 
