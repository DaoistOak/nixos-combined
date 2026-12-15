{
  config,
  lib,
  pkgs,
  ...
}:
let
  rofiTheme = "${config.xdg.configHome}/rofi/themes/catppuccin-macchiato-teal.rasi";
  rofiScripts = "${config.xdg.configHome}/rofi/script";

  applets = pkgs.writeShellApplication {
    name = "i3-rofi-applets";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.i3
      pkgs.pavucontrol
      pkgs.rofi
      pkgs.rofi-power-menu
      pkgs.systemd
      pkgs.util-linux
      pkgs.wireplumber
    ];
    text = builtins.replaceStrings [ "@rofiTheme@" "@rofiScripts@" ] [ rofiTheme rofiScripts ] (
      builtins.readFile ./src/polybar/i3-rofi-applets.sh
    );
  };

  barPython = pkgs.python3.withPackages (python-pkgs: [ python-pkgs.pygobject3 ]);

  giTypeLibPath = lib.makeSearchPath "lib/girepository-1.0" [
    pkgs.atk
    pkgs.cairo
    pkgs.gdk-pixbuf
    pkgs.glib
    pkgs.gtk3
    pkgs.pango
  ];

  verticalBar = pkgs.runCommand "i3-vertical-bar" { nativeBuildInputs = [ pkgs.makeWrapper ]; } ''
    mkdir -p "$out/bin"
    makeWrapper ${barPython}/bin/python "$out/bin/i3-vertical-bar" \
      --add-flags ${./src/vertical_bar.py} \
      --prefix GI_TYPELIB_PATH : ${lib.escapeShellArg giTypeLibPath} \
      --prefix XDG_DATA_DIRS : ${pkgs.gtk3}/share \
      --set GDK_BACKEND x11 \
      --set I3_ROFI_APPLETS ${applets}/bin/i3-rofi-applets
  '';
in
{
  home.packages = [
    applets
    pkgs.brightnessctl
    pkgs.i3
    pkgs.pavucontrol
    pkgs.wireplumber
    verticalBar
  ];

  # Stock i3bar and Polybar are horizontal; this dock is a true 32px
  # vertical panel. i3 cannot reserve left/right space itself, so use a
  # matching left gap (apps remain readable without relying on struts).
  # No Catppuccin value here needs duplicating: the bar embeds the
  # Catppuccin Macchiato palette with teal accents, and applets use
  # ${rofiTheme}.
  xsession.windowManager.i3.extraConfig = lib.mkBefore ''
    gaps left 32
  '';
}
