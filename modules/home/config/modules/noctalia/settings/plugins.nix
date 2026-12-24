{
  config,
  ...
}:

{
  # Noctalia merges every *.toml in ~/.config/noctalia/, so plugin configs
  # live here as managed xdg.configFile entries. Uncomment and fill in the
  # plugin sections you use (bar, panel, dock, widget, notification, …).
  #
  # Runtime inspection: `noctalia msg config-get <path>`, `noctalia msg bar-list`,
  # `noctalia msg panel-list`. Changes apply with `noctalia msg config-reload`.
  xdg.configFile."noctalia/plugins.toml" = {
    force = true;
    text = ''
      # ======================================================================
      # Noctalia plugin configurations
      # ======================================================================

      # ----------------------------------------------------------------------
      # [bar] — status bar(s)
      # ----------------------------------------------------------------------
      # Bars are configured per-instance. Example:
      #
      # [bar.main]
      # position = "top"
      # height = 30
      # monitor = 0
      # modules-left = ["hyprland/workspaces", "hyprland/window"]
      # modules-center = ["media"]
      # modules-right = ["cpu", "memory", "battery", "network", "volume", "clock"]
      # interval = 1.0

      # ----------------------------------------------------------------------
      # [panel] — panels (launcher, control-center, cheatsheet, clipboard, session, weather)
      # ----------------------------------------------------------------------
      # Panels are toggled with `noctalia msg panel-toggle <name>`.
      #
      # [panel.launcher]
      # keybind = "SUPER + X"
      # position = "center"
      #
      # [panel.control-center]
      # keybind = "SUPER + D"
      #
      # [panel.cheatsheet]
      # keybind = "SUPER + K"

      # ----------------------------------------------------------------------
      # [dock] — docks
      # ----------------------------------------------------------------------
      # [dock.main]
      # position = "bottom"
      # monitor = 0
      # icon-size = 24

      # ----------------------------------------------------------------------
      # [widget] — desktop widgets
      # ----------------------------------------------------------------------
      # [widget.clock]
      # position = "top-right"
      # format = "%H:%M"

      # ----------------------------------------------------------------------
      # [notification] — notifications
      # ----------------------------------------------------------------------
      # [notification]
      # position = "top-right"
      # max-visible = 5
      # timeout = 5

      # ----------------------------------------------------------------------
      # [hot_corner] / [screen_corner] — corner triggers
      # ----------------------------------------------------------------------
      # [hot_corner.top_right]
      # action = "panel-toggle:control-center"

    '';
  };

}
