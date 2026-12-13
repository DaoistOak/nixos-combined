{ config, pkgs, lib, ... }:
# i3: tiled X11 window manager.
#
# Enabled on the system side via `services.xserver.windowManager.i3.enable` in
# modules/system/config/desktop/default.nix (i3 is the default login session;
# Hyprland remains available in SDDM's session menu). This module writes the
# i3 config and enables the i3 user-session programs.
#
# Non-.nix assets (none here) would live in src/ per repo convention.
{
  programs.i3 = {
    enable = true;
    # i3 config written to ~/.config/i3/config. Mod4 = Super/Windows key;
    # ghostty is the terminal; rofi is the launcher (already configured in the
    # rofi module); i3status drives the bar; i3lock locks the screen.
    config = ''
      # i3 config (https://i3wm.org/docs/userguide.html)
      set $mod Mod4
      font pango:JetBrainsMono Nerd Font 11

      floating_modifier $mod

      # Start a terminal
      bindsym \$mod+Return exec ghostty

      # App launcher (rofi)
      bindsym \$mod+d exec rofi -show drun

      # Kill focused window
      bindsym \$mod+Shift+q kill

      # Focus movement (vim-style + arrows)
      bindsym \$mod+j focus left
      bindsym \$mod+k focus down
      bindsym \$mod+l focus up
      bindsym \$mod+semicolon focus right
      bindsym \$mod+Left focus left
      bindsym \$mod+Down focus down
      bindsym \$mod+Up focus up
      bindsym \$mod+Right focus right

      # Move focused window
      bindsym \$mod+Shift+j move left
      bindsym \$mod+Shift+k move down
      bindsym \$mod+Shift+l move up
      bindsym \$mod+Shift+semicolon move right
      bindsym \$mod+Shift+Left move left
      bindsym \$mod+Shift+Down move down
      bindsym \$mod+Shift+Up move up
      bindsym \$mod+Shift+Right move right

      # Split orientation
      bindsym \$mod+h split h
      bindsym \$mod+v split v

      # Fullscreen / layouts
      bindsym \$mod+f fullscreen toggle
      bindsym \$mod+s layout stacking
      bindsym \$mod+w layout tabbed
      bindsym \$mod+e layout toggle split
      bindsym \$mod+Shift+space floating toggle toggle
      bindsym \$mod+space focus mode_toggle

      # Workspaces 1-10
      bindsym \$mod+1 workspace number 1
      bindsym \$mod+2 workspace number 2
      bindsym \$mod+3 workspace number 3
      bindsym \$mod+4 workspace number 4
      bindsym \$mod+5 workspace number 5
      bindsym \$mod+6 workspace number 6
      bindsym \$mod+7 workspace number 7
      bindsym \$mod+8 workspace number 8
      bindsym \$mod+9 workspace number 9
      bindsym \$mod+0 workspace number 10

      bindsym \$mod+Shift+1 move container to workspace number 1
      bindsym \$mod+Shift+2 move container to workspace number 2
      bindsym \$mod+Shift+3 move container to workspace number 3
      bindsym \$mod+Shift+4 move container to workspace number 4
      bindsym \$mod+Shift+5 move container to workspace number 5
      bindsym \$mod+Shift+6 move container to workspace number 6
      bindsym \$mod+Shift+7 move container to workspace number 7
      bindsym \$mod+Shift+8 move container to workspace number 8
      bindsym \$mod+Shift+9 move container to workspace number 9
      bindsym \$mod+Shift+0 move container to workspace number 10

      # Urgent workspace
      bindsym \$mod+u [urgent="latest"] focus

      # Reload / restart / exit
      bindsym \$mod+Shift+c reload
      bindsym \$mod+Shift+r restart
      bindsym \$mod+Shift+e exec i3-nagbar -t warning -m "You pressed the exit shortcut. Do you really want to exit i3? This will end your X session." -b "Yes, exit i3" "i3-msg exit"

      # Resize mode
      bindsym \$mod+r mode "resize"
      mode "resize" {
          bindsym j resize shrink left 10 px or 10 ppt
          bindsym k resize grow down 10 px or 10 ppt
          bindsym l resize grow up 10 px or 10 ppt
          bindsym semicolon resize shrink right 10 px or 10 ppt
          bindsym Left resize shrink left 10 px or 10 ppt
          bindsym Down resize grow down 10 px or 10 ppt
          bindsym Up resize grow up 10 px or 10 ppt
          bindsym Right resize shrink right 10 px or 10 ppt
          bindsym Return mode "default"
          bindsym Escape mode "default"
      }

      # Bar with i3status
      bar {
          status_command i3status
          position top
          mode dock
          modifier $mod
          i3status_command i3status
      }

      # Lock screen
      bindsym \$mod+Shift+x exec i3lock -c 000000

      # Autostart
      exec --no-startup-id nm-applet

      # Window rules
      for_window [class="^.*"] border pixel 2
    '';
  };
}
