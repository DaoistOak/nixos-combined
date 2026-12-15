# Pinned packages — these stay at specific derivations even when nixpkgs updates.
#
# Format:
#   package.attr.path = prev.<same-or-different-attr-path>;
#
# The overlay in overlays/default.nix applies these overrides, so pinned packages
# are excluded from nixpkgs updates. Use `updt pins list` / `updt pins update`
# to manage this file.
#
# Example:
#   linux = prev.linuxPackages_latest;
#   firefox = prev.firefox;

{ prev, final, ... }:
{

}
