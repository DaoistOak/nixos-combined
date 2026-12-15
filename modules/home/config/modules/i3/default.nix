{
  config,
  lib,
  pkgs,
  ...
}:
let
  modifier = "Mod4";
  scripts = "${config.xdg.configHome}/hypr/scripts";
  rofiScripts = "${config.xdg.configHome}/rofi/script";
  rofiTheme = "${config.xdg.configHome}/rofi/themes/catppuccin-macchiato-teal.rasi";
  wallpaper = "/home/zeph/Wallpaper/Anime/Untitled.png";

  themeMod = import ../../themes/colors/_themes.nix { inherit lib; };
  macchiato = themeMod.themes.catppuccin.flavors.macchiato;
  hex = value: "#${value}";
  teal = hex macchiato.accents.teal;
  base = hex macchiato.base;
  mantle = hex macchiato.mantle;
  surface0 = hex macchiato.surface0;
  surface1 = hex macchiato.surface1;
  overlay0 = hex macchiato.overlay0;
  text = hex macchiato.text;
  red = hex macchiato.accents.red;

  cursor = config.home.pointerCursor;
  cursorName = cursor.name;
  cursorPackage = cursor.package;
  cursorPackageDirectory = lib.toLower cursorName;
  cursorSize = toString cursor.x11.size;
  cursorDefault = cursor.x11.defaultCursor;
  cursorPath = "${cursorPackage}/share/icons/${cursorPackageDirectory}/cursors/${cursorDefault}";

  rofiNetworkManager = pkgs.rofi-network-manager.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace network-manager.sh \
        --replace 'rofi -dmenu' 'rofi -dmenu -theme ${rofiTheme}'
    '';
  });

  i3KeybindShellInfo = pkgs.writeShellApplication {
    name = "i3-keybind-shell-info";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.i3
    ];
    text = ''
      printf '%s\n' '{"version":1}' '['
      printf '[],'
      while :; do
          mode=$(i3-msg -t get_tree 2>/dev/null | grep -o '"binding_mode":"[^"]*"' | head -1 | cut -d'"' -f4)
          if [ -z "$mode" ] || [ "$mode" = "default" ]; then
              label="i3"
          else
              label="$mode"
          fi
          printf '[{"name":"keybind-shell","full_text":"%s · Shift+s screenshot · k keyviz · Escape","align":"center","color":"#8bd5ca"}]\n' "$label"
          sleep 5
      done
    '';
  };
in
{
  home.packages = [
    i3KeybindShellInfo
    pkgs.copyq
    pkgs.feh
    pkgs.ksuperkey
    pkgs.networkmanagerapplet
    pkgs.rofi-power-menu
    pkgs.xsetroot
    pkgs.xwininfo
    rofiNetworkManager
  ]; # Rofi itself is provided by modules/home/config/modules/rofi.

  xdg.configFile."i3/invert-trackpad-scroll.sh".source = ./src/invert-trackpad-scroll.sh;

  xdg.configFile."i3/startup-i3.sh".source = pkgs.replaceVars ./src/startup-i3.sh {
    inherit wallpaper;
    cursorPath = cursorPath;
    cursorSize = cursorSize;
    invertTrackpadScroll = "${config.xdg.configHome}/i3/invert-trackpad-scroll.sh";
  };

  xdg.dataFile."icons/${cursorName}".source =
    lib.mkForce "${cursorPackage}/share/icons/${cursorPackageDirectory}";

  xsession.windowManager.i3 = {
    enable = true;

    config = {
      inherit modifier;
      menu = "rofi -show drun -theme ${rofiTheme}";
      keybindings = { };
      keycodebindings = { };
      modes = { };
      bars = [
        {
          position = "top";
          statusCommand = "${i3KeybindShellInfo}/bin/i3-keybind-shell-info";
          extraConfig = ''
            height 18
            padding 2
            workspace_buttons no
            tray_output none
            binding_mode_indicator no
            font pango:JetBrainsMono Nerd Font 8

            colors {
                background #181926
                statusline #cad3f5
                separator #8bd5ca
            }
          '';
        }
      ];

      # Catppuccin Macchiato palette with the teal accent throughout.
      colors = lib.mkForce {
        background = base;
        focused = {
          border = teal;
          background = base;
          text = text;
          indicator = teal;
          childBorder = teal;
        };
        focusedInactive = {
          border = surface1;
          background = base;
          text = text;
          indicator = surface1;
          childBorder = surface1;
        };
        unfocused = {
          border = surface0;
          background = base;
          text = overlay0;
          indicator = surface0;
          childBorder = surface0;
        };
        urgent = {
          border = red;
          background = base;
          text = red;
          indicator = red;
          childBorder = red;
        };
        placeholder = {
          border = surface0;
          background = base;
          text = overlay0;
          indicator = surface0;
          childBorder = surface0;
        };
      };
    };

    extraConfig = ''
      set $mod ${modifier}
      set $scripts ${scripts}
      set $rofi_scripts ${rofiScripts}
      set $rofi_theme ${rofiTheme}

      # i3-only wallpaper, bar, input, tray, and session startup.
      exec --no-startup-id sh ${config.xdg.configHome}/i3/startup-i3.sh

      # Workspace controls
      bindsym $mod+1 workspace number 1
      bindsym $mod+2 workspace number 2
      bindsym $mod+3 workspace number 3
      bindsym $mod+4 workspace number 4
      bindsym $mod+5 workspace number 5
      bindsym $mod+6 workspace number 6
      bindsym $mod+7 workspace number 7
      bindsym $mod+8 workspace number 8
      bindsym $mod+9 workspace number 9
      bindsym $mod+0 workspace number 10
      bindsym $mod+Shift+1 move container to workspace number 1
      bindsym $mod+Shift+2 move container to workspace number 2
      bindsym $mod+Shift+3 move container to workspace number 3
      bindsym $mod+Shift+4 move container to workspace number 4
      bindsym $mod+Shift+5 move container to workspace number 5
      bindsym $mod+Shift+6 move container to workspace number 6
      bindsym $mod+Shift+7 move container to workspace number 7
      bindsym $mod+Shift+8 move container to workspace number 8
      bindsym $mod+Shift+9 move container to workspace number 9
      bindsym $mod+Shift+0 move container to workspace number 10

      # Window controls
      bindsym $mod+Left focus left
      bindsym $mod+Down focus down
      bindsym $mod+Up focus up
      bindsym $mod+Right focus right
      bindsym $mod+j focus down
      bindsym $mod+k focus up
      bindsym $mod+l focus right
      bindsym $mod+Shift+Left move left
      bindsym $mod+Shift+Down move down
      bindsym $mod+Shift+Up move up
      bindsym $mod+Shift+Right move right
      bindsym $mod+Shift+h move left
      bindsym $mod+Shift+j move down
      bindsym $mod+Shift+k move up
      bindsym $mod+Shift+l move right
      bindsym $mod+c kill
      bindsym $mod+Shift+q kill
      bindsym $mod+f fullscreen toggle
      bindsym $mod+Shift+space floating toggle
      bindsym $mod+space focus mode_toggle
      bindsym $mod+a focus parent
      bindsym $mod+w layout tabbed
      bindsym $mod+Shift+w layout toggle split
      bindsym $mod+r mode resize

      mode resize {
          bindsym Left resize shrink width 10 px or 10 ppt
          bindsym Down resize grow height 10 px or 10 ppt
          bindsym Up resize shrink height 10 px or 10 ppt
          bindsym Right resize grow width 10 px or 10 ppt
          bindsym h resize shrink width 10 px or 10 ppt
          bindsym j resize grow height 10 px or 10 ppt
          bindsym k resize shrink height 10 px or 10 ppt
          bindsym l resize grow width 10 px or 10 ppt
          bindsym Escape mode default
          bindsym Return mode default
      }

      # XF86 keys
      bindsym XF86AudioRaiseVolume exec --no-startup-id $scripts/volume.sh up
      bindsym XF86AudioLowerVolume exec --no-startup-id $scripts/volume.sh down
      bindsym XF86AudioMute exec --no-startup-id $scripts/volume.sh mute
      bindsym XF86AudioMicMute exec --no-startup-id $scripts/mic-mute.sh
      bindsym XF86MonBrightnessUp exec --no-startup-id $scripts/brightness.sh up
      bindsym XF86MonBrightnessDown exec --no-startup-id $scripts/brightness.sh down
      bindsym XF86KbdBrightnessUp exec --no-startup-id brightnessctl -d platform::kbd_backlight set +1
      bindsym XF86KbdBrightnessDown exec --no-startup-id brightnessctl -d platform::kbd_backlight set 1-
      bindsym XF86AudioNext exec --no-startup-id playerctl next
      bindsym XF86AudioPlay exec --no-startup-id playerctl play-pause
      bindsym XF86AudioPrev exec --no-startup-id playerctl previous
      bindsym XF86RFKill exec --no-startup-id $scripts/airplane-mode.sh
      bindsym XF86SelectiveScreenshot exec --no-startup-id flameshot gui
      bindsym XF86PowerOff exec --no-startup-id rofi -show power-menu -modi "power-menu:rofi-power-menu --choices=logout" -theme $rofi_theme

      # Global app launching
      bindsym $mod+Return exec --no-startup-id $scripts/launch-terminal.sh tmux
      bindsym $mod+o exec --no-startup-id opencode
      bindsym $mod+h exec --no-startup-id sh -c 'hermes dashboard --no-open && chromium --app=http://127.0.0.1:9119 --class=hermes'

      # Rofi application launcher + system menus.
      bindsym $mod+d exec --no-startup-id rofi -show drun -theme $rofi_theme
      bindsym $mod+Shift+d exec --no-startup-id rofi -show run -theme $rofi_theme
      bindsym $mod+x exec --no-startup-id rofi -show power-menu -modi "power-menu:rofi-power-menu" -theme $rofi_theme
      bindsym $mod+Shift+e exec --no-startup-id rofi -show power-menu -modi "power-menu:rofi-power-menu --choices=logout" -theme $rofi_theme
      bindsym $mod+n exec --no-startup-id rofi-network-manager
      bindsym $mod+b exec --no-startup-id $rofi_scripts/bluetooth.sh

      # Clipboard menu replacement.
      bindsym $mod+v exec --no-startup-id copyq toggle

      # Layers
      bindsym $mod+t mode terminal-apps
      bindsym $mod+e mode apps
      bindsym $mod+m mode messaging
      bindsym $mod+s mode shell-launch

      mode terminal-apps {
          bindsym Return exec --no-startup-id $scripts/launch-terminal.sh tmux; mode default
          bindsym b exec --no-startup-id $scripts/launch-terminal.sh btop; mode default
          bindsym c exec --no-startup-id $scripts/launch-terminal.sh $scripts/cava-auto.sh; mode default
          bindsym n exec --no-startup-id $scripts/launch-terminal.sh tmux new-session -A -s nvim nvim; mode default
          bindsym h exec --no-startup-id $scripts/launch-terminal.sh tmux new-session -A -s herdr herdr; mode default
          bindsym d exec --no-startup-id $scripts/launch-terminal.sh; mode default
          bindsym s exec --no-startup-id qs ipc -c terminal-switcher call terminal-switcher toggle; mode default
          bindsym f exec --no-startup-id $scripts/launch-terminal.sh nix run nixpkgs#fastfetch; mode default
          bindsym o exec --no-startup-id $scripts/launch-terminal.sh --cwd ~/.config/nixos; mode default
          bindsym a exec --no-startup-id $scripts/launch-terminal.sh --cwd ~ opencode; mode default
          bindsym Escape mode default
      }

      mode apps {
          bindsym w mode apps-web
          bindsym e mode apps-editor
          bindsym f mode apps-file
          bindsym m mode apps-media
          bindsym g mode apps-games
          bindsym a mode apps-ai
          bindsym p exec --no-startup-id keepassxc; mode default
          bindsym v exec --no-startup-id virt-manager; mode default
          bindsym Escape mode default
      }

      mode apps-web {
          bindsym Return exec --no-startup-id zen; mode default
          bindsym b exec --no-startup-id brave; mode default
          bindsym z exec --no-startup-id zen; mode default
          bindsym f exec --no-startup-id firefox; mode default
          bindsym Shift+f exec --no-startup-id firefox --private-window; mode default
          bindsym q exec --no-startup-id qutebrowser; mode default
          bindsym Escape mode default
      }

      mode apps-editor {
          bindsym Return exec --no-startup-id cursor --classic; mode default
          bindsym c exec --no-startup-id cursor --classic; mode default
          bindsym k exec --no-startup-id kate; mode default
          bindsym n exec --no-startup-id neovide; mode default
          bindsym Escape mode default
      }

      mode apps-file {
          bindsym Return exec --no-startup-id $scripts/launch-terminal.sh yazi; mode default
          bindsym d exec --no-startup-id dolphin; mode default
          bindsym y exec --no-startup-id $scripts/launch-terminal.sh yazi; mode default
          bindsym p exec --no-startup-id pcmanfm; mode default
          bindsym c mode apps-file-open
          bindsym Escape mode default
      }

      mode apps-file-open {
          bindsym h exec --no-startup-id $scripts/launch-terminal.sh yazi ~; mode default
          bindsym d exec --no-startup-id $scripts/launch-terminal.sh yazi ~/Downloads; mode default
          bindsym p exec --no-startup-id $scripts/launch-terminal.sh yazi ~/Pictures; mode default
          bindsym c exec --no-startup-id $scripts/launch-terminal.sh yazi ~/Documents; mode default
          bindsym Escape mode default
      }

      mode apps-media {
          bindsym Return exec --no-startup-id cantata; mode default
          bindsym c exec --no-startup-id cantata; mode default
          bindsym m exec --no-startup-id mpv; mode default
          bindsym Escape mode default
      }

      mode apps-games {
          bindsym Return exec --no-startup-id lutris; mode default
          bindsym s exec --no-startup-id steam; mode default
          bindsym l exec --no-startup-id lutris; mode default
          bindsym Escape mode default
      }

      mode apps-ai {
          bindsym Return exec --no-startup-id $scripts/launch-ai.sh gemini; mode default
          bindsym g exec --no-startup-id $scripts/launch-ai.sh gemini; mode default
          bindsym c exec --no-startup-id $scripts/launch-ai.sh chatgpt; mode default
          bindsym p exec --no-startup-id $scripts/launch-ai.sh perplexity; mode default
          bindsym l exec --no-startup-id $scripts/launch-ai.sh claude; mode default
          bindsym x exec --no-startup-id $scripts/launch-ai.sh grok; mode default
          bindsym o exec --no-startup-id $scripts/launch-ai-opencode.sh; mode default
          bindsym h exec --no-startup-id $scripts/launch-ai-hermes.sh; mode default
          bindsym Escape mode default
      }

      mode messaging {
          bindsym Return exec --no-startup-id flatpak run com.viber.Viber; mode default
          bindsym v exec --no-startup-id flatpak run com.viber.Viber; mode messaging-viber
          bindsym t exec --no-startup-id telegram-desktop; mode default
          bindsym d exec --no-startup-id vesktop; mode default
          bindsym w exec --no-startup-id ferdium; mode messaging-whatsapp
          bindsym f exec --no-startup-id ferdium; mode default
          bindsym a exec --no-startup-id sh -c 'flatpak run com.viber.Viber & vesktop & ferdium &'; mode default
          bindsym Escape mode default
      }

      mode messaging-viber {
          bindsym d exec --no-startup-id xdg-open ~/Documents/ViberDownloads; mode default
          bindsym Escape mode default
      }

      mode messaging-whatsapp {
          bindsym d exec --no-startup-id xdg-open ~/Downloads; mode default
          bindsym Escape mode default
      }

      mode shell-launch {
          bindsym Shift+s exec --no-startup-id flameshot gui; mode default
          bindsym k exec --no-startup-id keyviz; mode default
          bindsym Escape mode default
      }
    '';
  };
}
