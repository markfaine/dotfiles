#!/usr/bin/bash

DIST="$(lsb_release -ds | awk '{ print $1 }')"
BACKUP_DIR="/mnt/d/backup/dist/$DIST"
EXCLUDE_FILE="$HOME/.local/bin/backup_excludes.txt"

# Ensure mount point exists and is mounted
if [[ ! -d "$BACKUP_DIR" ]]; then
  sudo mount -t drvfs d: /mnt/d
fi

if [[ ! -d "$BACKUP_DIR" ]]; then
  echo "Could not mount /mnt/d"
  exit 1
fi

stamp="$(date "+%Y-%m-%d-%H-%M-%S")"

# HOME
# Improved tar command with excludes
sudo tar -cJf "$BACKUP_DIR/home_backup-$stamp.tar.xz" \
  --exclude-from="$EXCLUDE_FILE" \
  -C /home/ mfaine/

# Remove backups older than 5 days
sudo find "$BACKUP_DIR" -type f -name "home_backup-*" -mtime +5 -delete

# /usr/local/bin
# Improved tar command with excludes
sudo tar -cJf "$BACKUP_DIR/usr_local_bin_backup-$stamp.tar.xz" \
  --exclude-from="$EXCLUDE_FILE" \
  -C /usr/local bin/

# /usr/local/bin
# Remove backups older than 5 days
sudo find "$BACKUP_DIR" -type f -name "usr_local_bin_backup-*" -mtime +5 -delete

# /etc
# Improved tar command with excludes
sudo tar -cJf "$BACKUP_DIR/etc_backup-$stamp.tar.xz" \
  --exclude-from="$EXCLUDE_FILE" \
  -C / etc/

# /usr/local/bin
# Remove backups older than 5 days
sudo find "$BACKUP_DIR" -type f -name "etc_backup-*" -mtime +5 -delete
