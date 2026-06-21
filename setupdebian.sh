#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "=================================================="
echo " Starting Debian i3WM & URXVT Installation        "
echo "=================================================="

# 1. Update and Install Debian Packages
echo "Updating package repositories..."
sudo apt update && sudo apt upgrade -y

echo "Installing core i3 components and rxvt-unicode..."
PACKAGES=(
    i3 i3status i3lock dmenu xorg xinit 
    nitrogen picom rxvt-unicode rofi 
    lightdm lightdm-gtk-greeter 
    fonts-dejavu lxappearance thunar network-manager
)

sudo apt install -y "${PACKAGES[@]}"

# 2. Create Configuration Directories
echo "Creating user configuration folders..."
mkdir -p "$HOME/.config/i3"
mkdir -p "$HOME/.config/picom"
mkdir -p "$HOME/Pictures/Wallpapers"

# 3. Create Custom .Xresources Configuration for URXVT
# This gives urxvt a dark theme, proper padding, and scalable fonts
echo "Configuring rxvt-unicode (URXVT) visual styling..."
cat << 'EOF' > "$HOME/.Xresources"
! URXVT Configuration
urxvt*termName: rxvt-256color

! Font settings (Uses DejaVu Sans Mono scalable xft font)
urxvt*font: xft:DejaVu Sans Mono:size=10
urxvt*boldFont: xft:DejaVu Sans Mono:bold:size=10

! Visual styling and geometry
urxvt*geometry: 80x24
urxvt*internalBorder: 12
urxvt*scrollBar: false

! Color scheme (Dark Charcoal Theme)
urxvt*background: #1c1c1c
urxvt*foreground: #d0d0d0
urxvt*cursorColor: #ffffff

! Terminal Colors 0-15
urxvt*color0:  #1c1c1c
urxvt*color1:  #af5f5f
urxvt*color2:  #5faf5f
urxvt*color3:  #dfaf5f
urxvt*color4:  #5f87af
urxvt*color5:  #af87af
urxvt*color6:  #5fafaf
urxvt*color7:  #e4e4e4
urxvt*color8:  #626262
urxvt*color9:  #d75f5f
urxvt*color10: #87d787
urxvt*color11: #ffd787
urxvt*color12: #87afd7
urxvt*color13: #d7afd7
urxvt*color14: #87dfdf
urxvt*color15: #ffffff
EOF

# Merge the new Xresources configuration right away
xrdb -merge "$HOME/.Xresources" || true

# 4. Generate Custom Base i3 Configuration
echo "Writing custom i3 configuration..."
cat << 'EOF' > "$HOME/.config/i3/config"
# i3wm Debian Custom Configuration
set $mod Mod1

# Font for window titles and bar
font pango:DejaVu Sans Mono 10

# Use Mouse+$mod to drag floating windows
floating_modifier $mod

# Start terminal (rxvt-unicode)
bindsym $mod+Return exec urxvt

# Kill focused window
bindsym $mod+Shift+q kill

# Start Rofi App Launcher
bindsym $mod+d exec --no-startup-id rofi -show drun

# Change focus via mod + arrow keys
bindsym $mod+Left focus left
bindsym $mod+Down focus down
bindsym $mod+Up focus up
bindsym $mod+Right focus right

# Move focused window via mod + Shift + arrow keys
bindsym $mod+Shift+Left move left
bindsym $mod+Shift+Down move down
bindsym $mod+Shift+Up move up
bindsym $mod+Shift+Right move right

# Split in horizontal/vertical orientation
bindsym $mod+h split h
bindsym $mod+v split v

# Enter fullscreen mode
bindsym $mod+f fullscreen toggle

# Toggle tiling/floating
bindsym $mod+Shift+space floating toggle

# Switch to workspace
bindsym $mod+1 workspace number 1
bindsym $mod+2 workspace number 2
bindsym $mod+3 workspace number 3
bindsym $mod+4 workspace number 4

# Move focused container to workspace
bindsym $mod+Shift+1 move container to workspace number 1
bindsym $mod+Shift+2 move container to workspace number 2
bindsym $mod+Shift+3 move container to workspace number 3
bindsym $mod+Shift+4 move container to workspace number 4
# Restart i3 in-place
bindsym $mod+Shift+r restart

# Exit i3 session
bindsym $mod+Shift+e exec "i3-nagbar -t warning -m 'Exit i3?' -B 'Yes' 'i3-msg exit'"

# Autostart Applications
exec --no-startup-id xrdb -merge ~/.Xresources
exec --no-startup-id picom -b
exec --no-startup-id nitrogen --restore

# Bar configuration
bar {
        status_command i3status
        position bottom
}
EOF

# 5. Generate Minimal Picom Configuration
echo "Writing basic compositor settings..."
cat << 'EOF' > "$HOME/.config/picom/picom.conf"
backend = "xrender";
vsync = true;
active-opacity = 1.0;
inactive-opacity = 0.95;
frame-opacity = 1.0;
inactive-opacity-override = false;
EOF

echo "=================================================="
echo " Installation finished successfully!             "
echo "=================================================="
echo "Next Steps:"
echo "1. Reboot and select 'i3' at your login screen."
echo "2. Press Super+Return to launch URXVT."