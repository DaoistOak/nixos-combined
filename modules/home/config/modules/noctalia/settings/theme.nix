{
  config,
  lib,
  ...
}:

let
  themeMod = import ../../../themes/colors/_themes.nix { inherit lib; };
  themeSel = themeMod.readSelection ../../../colors/src/selection;
in
{
  # Noctalia theme follows the active theme selection (src/selection):
  # `catppuccin macchiato teal` → dark mode, etc. Rebuild after `theme set` to
  # pick up the new polarity.
  programs.noctalia.settings.theme = lib.mkForce {
    source = "custom";
    custom_palette = "themeswapper";
    mode = if themeSel.r.polarity == "light" then "light" else "dark";
  };

}
