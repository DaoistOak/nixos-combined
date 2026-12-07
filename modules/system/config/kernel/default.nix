{ config, pkgs, lib, ... }:
{
  # Latest mainline kernel (`pkgs.linuxPackages_latest`); custom kernel
  # overrides commented out. (`pkgs.linuxPackages` would be the NixOS default.)
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # ---- custom kernel: commented out ----
  # The CachyOS bore+BTTF kernel (with LTO). Single point of ownership so a
  # kernel bump is a one-line change in this file.
  # boot.kernelPackages = lib.mkForce pkgs.cachyosKernels.linuxPackages-cachyos-bore-lto;

}
