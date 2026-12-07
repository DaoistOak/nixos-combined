{ config, pkgs, lib, inputs, ... }:

let
  # Plymouth boot splash. The stock nixos-loading-white theme is copied and
  # recolored to the theme-changer accent at build time. The theme path
  # is provided by the nixos-loading-plymouth input (patched with the
  # desired accent). The white variant ships transparent-bg PNG frames of
  # the wordmark + lambda arms; -colorize swaps white to the accent while
  # keeping the anti-aliased luminance ramp and the theme's own dark
  # gradient background.
  themeMod = import ../../../home/config/themes/colors/_themes.nix { inherit lib; };
  themeSel = themeMod.readSelection ../../../home/config/themes/colors/src/selection;

  nixosLoadingTheme = pkgs.runCommand "plymouth-nixos-loading-${themeSel.r.accent}" { } ''
    themeDir="$out/share/plymouth/themes/nixos-loading-white"
    mkdir -p "$themeDir"
    cp -r ${inputs.nixos-loading-plymouth.packages.${pkgs.stdenv.hostPlatform.system}.nixos-loading-white}/share/plymouth/themes/nixos-loading-white/* "$themeDir/"
    chmod -R u+w "$themeDir"
    for f in "$themeDir"/frame-*.png; do
      ${pkgs.imagemagick}/bin/magick "$f" -fill '#${themeSel.r.accent}' -colorize 100 "$f"
    done
    # Point at our recolored copy. NixOS rewrites these paths for the
    # initrd (boot) theme, but NOT for the shutdown rootfs copy in
    # /etc/plymouth/themes, which would otherwise read the original
    # (un-recolored) frames from the upstream source.
    sed -i \
      -e "s,^ImageDir=.*,ImageDir=$themeDir," \
      -e "s,^ScriptFile=.*,ScriptFile=$themeDir/nixos-loading.script," \
      "$themeDir/nixos-loading-white.plymouth"
  '';
in
{
  boot.plymouth = {
    theme = "nixos-loading-white";
    themePackages = [ nixosLoadingTheme ];
  };
}
