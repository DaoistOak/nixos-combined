{
  config,
  pkgs,
  lib,
  ...
}:
let
  # kvantum (the Kvantum QtQuick QML module isn't installed, so it crashes and
  # pkexec auto-denies). Instead we point its dialog at KDE's "org.kde.desktop"
  # QtQuick style (qqc2-desktop-style) so it renders with the catppuccin color
  # scheme, while regular Qt widgets keep kvantum. A wrapper script is used
  # because hl.exec_cmd doesn't reliably pass env assignments/flags.
  polkitAgentWrapper = pkgs.writeShellScriptBin "polkit-kde-agent-wrapper" ''
    exec ${pkgs.coreutils}/bin/env \
      -u QT_STYLE_OVERRIDE \
      QT_QUICK_CONTROLS_STYLE=org.kde.desktop \
      ${pkgs.kdePackages.polkit-kde-agent-1}/libexec/polkit-kde-authentication-agent-1
  '';
in
{
  wayland.windowManager.hyprland.settings = {

    env = [
      # Environment variables for Hyprland and other apps
      {
        _args = [
          "NIXOS_OZONE_WL"
          "1"
        ];
      }
      {
        _args = [
          "XDG_CURRENT_DESKTOP"
          "Hyprland"
        ];
      }
      {
        _args = [
          "XDG_SESSION_TYPE"
          "wayland"
        ];
      }
      {
        _args = [
          "XDG_SESSION_DESKTOP"
          "Hyprland"
        ];
      }
      {
        _args = [
          "TERMINAL"
          "ghostty"
        ];
      }
      {
        _args = [
          "BROWSER"
          "zen"
        ];
      }
      {
        _args = [
          "HYPRCURSOR_THEME"
          "catppuccin-macchiato-light-cursors"
        ];
      }
      {
        _args = [
          "HYPRCURSOR_SIZE"
          "32"
        ];
      }
      {
        _args = [
          "QT_WAYLAND_DISABLE_WINDOWDECORATION"
          "1"
        ];
      }
      {
        _args = [
          "QT_QPA_PLATFORM"
          "wayland"
        ];
      }
      {
        _args = [
          "GDK_BACKEND"
          "wayland,x11,*"
        ];
      }
      {
        _args = [
          "XCURSOR_THEME"
          "catppuccin-macchiato-light-cursors"
        ];
      }
      {
        _args = [
          "XCURSOR_SIZE"
          "32"
        ];
      }
      # {
      #   _args = [ "WLR_DRM_DEVICES" "/dev/dri/card1" ];
      # }
      # {
      #   _args = [ "WLR_RENDER_DRM_DEVICE" "/dev/dri/renderD128" ];
      # }
      {
        _args = [
          "MOZ_ENABLE_WAYLAND"
          "1"
        ];
      }
      {
        _args = [
          "CLUTTER_BACKEND"
          "wayland"
        ];
      }
    ];

    on = {
      _args = [
        "hyprland.start"
        (lib.generators.mkLuaInline ''
                    function()
          -- Export Wayland/session env vars to systemd user services so
          -- gnome-keyring (Secret Service) and other dbus-activated services
          -- see WAYLAND_DISPLAY / XDG_CURRENT_DESKTOP.
                      hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

          -- Launch the shell / bar
                      hl.exec_cmd("noctalia")
                      -- Follow Hyprland submaps: show the Keymap overlay bar when a
                        -- submap is active, hide it back to default.
                        hl.exec_cmd("${config.xdg.configHome}/hypr/scripts/submap-bar.sh")
                        -- GUI polkit authentication agent (KDE). Launched from Hyprland so
                        -- it inherits the full graphical env (DISPLAY, WAYLAND, session bus)
                        -- and can register with polkitd. The wrapper strips QT_STYLE_OVERRIDE
                        -- (Kvantum QtQuick QML would crash the dialog) and sets the
                        -- "org.kde.desktop" QtQuick style so it matches catppuccin.
                        hl.exec_cmd("${polkitAgentWrapper}/bin/polkit-kde-agent-wrapper")
                      -- Launch notifications service (swaync or mako)
                      hl.exec_cmd("/run/current-system/sw/bin/nm-applet")
                      -- Volume and brightness OSD (avizo). avizo-client needs the
                      -- avizo-service daemon; guard so repeated start handlers never
                      -- spawn a second instance.
                      hl.exec_cmd("pgrep -x avizo-service >/dev/null 2>&1 || avizo-service")

                      -- Idle and power management
                      -- hl.exec_cmd("hypridle") -- disabled: run as systemd user unit via home-manager services.hypridle

                      -- Application autostarts
                      -- hl.exec_cmd("copyq")
                      hl.exec_cmd("wl-paste --watch cliphist store")
                      hl.exec_cmd("syncthingtray")

                      -- Wallpaper is disabled (hyprwinwrap widgets provide the backdrop)
                      -- hl.exec_cmd("swaybg -m fill -i ~/Wallpaper/Image34.jpg")

                      -- Run the custom autostart script
                      -- hl.exec_cmd("~/.config/hypr/scripts/restartbar&wall.sh")
                      hl.exec_cmd("~/bin/keyboard_led_control.sh")
                      hl.exec_cmd("~/bin/hyprland-clean")

                      -- Session restore
                      hl.exec_cmd("${config.xdg.configHome}/hypr/scripts/session-restore.sh")

                      -- Quickshell overview
                      hl.exec_cmd("qs -c overview")
                      -- Quickshell theme switcher (floating capsule, super+t)
                      hl.exec_cmd("qs -c themeswitcher")
                      -- Quickshell terminal switcher (floating capsule, super+t, s)
                      hl.exec_cmd("qs -c terminal-switcher")
                      -- Launching hyprshade for window effects
                      hl.exec_cmd("hyprsunset")
                      -- Rotate the active window's gradient border toward the cursor
                      -- (border-angle daemon for the primary -> secondary border).
                      hl.exec_cmd("${config.xdg.configHome}/hypr/scripts/border-rotate.sh on")

                      -- Hermes webapp: exec once at Hyprland start (launches the gateway
                      -- Webapp window via launch-ai-hermes.sh; focuses it if already open).
                      hl.exec_cmd("${config.xdg.configHome}/hypr/scripts/launch-ai-hermes.sh")
                    end
        '')
      ];
    };
  };
}
