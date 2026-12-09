#!/bin/bash
# Automatically move to the Dotfiles directory, no matter where you run this from
cd "$(dirname "$0")"

echo "Backing up configs to ~/Dotfiles..."

# Create directories
mkdir -p .config

# Copy all your hard work
cp -r ~/.config/sway .config/
cp -r ~/.config/waybar .config/
cp -r ~/.config/wofi .config/
cp -r ~/.config/foot .config/
cp -r ~/.config/themes .config/
cp -r ~/.config/mako .config/
cp -r ~/.config/nvim .config/
cp -r ~/.config/fastfetch .config/
cp -r ~/.config/yazi .config/
cp ~/.bashrc .

# Stage and commit changes
git add .
git commit -m "Update dotfiles: $(date +'%Y-%m-%d %H:%M')"
echo "✅ Backup complete!"
