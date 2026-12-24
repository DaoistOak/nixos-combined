{ config, pkgs, ... }:
{
  wayland.windowManager.hyprland.extraConfig = ''
    hl.define_submap("shell-widgets", "reset", function()
      hl.bind("escape", hl.dsp.submap("reset"), { description = "Exit widgets mode" })
    end)
  '';
}
