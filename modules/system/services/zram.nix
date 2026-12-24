{ config, pkgs, lib, ... }:
{
  zramSwap = {
    enable = true;
    # zram is the primary runtime swap for desktop responsiveness.
    # Disk swap is NOT used at runtime — it is only activated by hibernatePre
    # immediately before hibernation and deactivated by hibernatePost after resume.
    memoryPercent = 10;
    algorithm = "zstd";
    priority = 100;
  };
}
