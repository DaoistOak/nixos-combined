{
  config,
  pkgs,
  inputs,
  ...
}:

{
  wayland.windowManager.hyprland = {
    plugins = [
      inputs.hypr-dynamic-cursors.packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.hyprland-scroll-overview.packages.${pkgs.stdenv.hostPlatform.system}.scrolloverview

      pkgs.hyprEdgehover
      # pkgs.hyprWinwrap — removed: contributed to Hyplnd SIGABRT crashes
      # (DRM atomic-commit failure during render). Re-add only if needed.
    ];
  };
}
