#!/bin/bash
# Zed Settings Sync Script for Linux
# Saves/Restores configuration to/from a GitHub repository

REPO_URL="git@github.com:markfaine/zed.git" # Change this to your private repository URL
ZED_DIR="$HOME/.config/zed"

# Ensure the local Zed directory exists
mkdir -p "$ZED_DIR"

backup_zed() {
  echo "📦 Backing up Zed settings..."
  cd "$ZED_DIR" || exit

  # Initialize Git if not already done
  if [ ! -d ".git" ]; then
    git init
    git remote add origin "$REPO_URL"
    git branch -M main
  fi

  # Add files, commit, and push
  git add settings.json keymap.json tasks.json 2>/dev/null
  git commit -m "Sync Zed configuration: $(date +'%Y-%m-%d %H:%M:%S')"
  git push -u origin main
  echo "✅ Backup complete!"
}

restore_zed() {
  echo "📥 Restoring Zed settings..."
  cd "$ZED_DIR" || exit

  if [ ! -d ".git" ]; then
    git init
    git remote add origin "$REPO_URL"
    git fetch
    git checkout -f main
  else
    git pull origin main
  fi
  echo "✅ Restore complete!"
}

case "$1" in
backup) backup_zed ;;
restore) restore_zed ;;
*) echo "Usage: $0 {backup|restore}" ;;
esac
