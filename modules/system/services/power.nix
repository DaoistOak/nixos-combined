{
  config,
  pkgs,
  lib,
  ...
}:
let
  # AC/battery power limit management via ryzenadj. Defined once and
  # referenced by the boot service and the udev ACAD runtime rule.
  applyAcPower = pkgs.writeShellScript "apply-ac-power" ''
    set -u
    ONLINE="$$(cat /sys/class/power_supply/ACAD/online 2>/dev/null || echo 0)"
    if [ "$$ONLINE" = "1" ]; then
      ${pkgs.ryzenadj}/bin/ryzenadj \
        --stapm-limit=54000 --fast-limit=60000 --slow-limit=54000 --tctl-temp=95 \
        2>/dev/null || true
      echo $((65535 * 60 / 100)) > /sys/class/backlight/amdgpu_bl1/brightness 2>/dev/null || true
    else
      ${pkgs.ryzenadj}/bin/ryzenadj \
        --stapm-limit=25000 --fast-limit=30000 --slow-limit=25000 --tctl-temp=90 \
        2>/dev/null || true
      echo $((65535 * 30 / 100)) > /sys/class/backlight/amdgpu_bl1/brightness 2>/dev/null || true
    fi
  '';

  # Hibernation: the image goes to the disk swap (resume=UUID=c90c...), while
  # zram stays as runtime swap for the desktop. Before hibernation, reset/prime
  # the disk swap so a stale hibernation image can't eat the free space (the
  # kernel saw ~6G available vs ~30G of swap) and lift the image cap / drop
  # caches so the image is as small as possible. Everything is in RAM at this
  # point, so resetting the disk swap is safe. zram is deliberately left on:
  # the resume= device is the image target, and zram is the fast runtime swap.
  hibernatePre = pkgs.writeShellScript "hibernate-pre" ''
    echo 0 > /sys/power/image_size 2>/dev/null || true
    sync
    echo 3 > /proc/sys/vm/drop_caches 2>/dev/null || true
    # Reset the disk swap (the resume= target) so a stale hibernation image
    # can't consume the free space. swapoff/swapon keeps the swap UUID, so
    # resume=UUID=... still matches; only re-mkswap with that UUID if the
    # header was actually wiped.
    if ${pkgs.gnugrep}/bin/grep -q '^/dev/nvme0n1p3' /proc/swaps 2>/dev/null; then
      ${pkgs.util-linux}/bin/swapoff /dev/nvme0n1p3 2>/dev/null || true
    fi
    if ! ${pkgs.gnugrep}/bin/grep -q '^/dev/nvme0n1p3' /proc/swaps 2>/dev/null; then
      if ! ${pkgs.util-linux}/bin/swapon -p 100 /dev/nvme0n1p3 2>/dev/null; then
        resume_uuid="$(cat /proc/cmdline | tr ' ' '\n' | grep '^resume=UUID=' | cut -d= -f3)"
        if [ -n "$resume_uuid" ]; then
          ${pkgs.util-linux}/bin/mkswap -u "$resume_uuid" /dev/nvme0n1p3 >/dev/null 2>&1 || true
          ${pkgs.util-linux}/bin/swapon -p 100 /dev/nvme0n1p3 2>/dev/null || true
        fi
      fi
    fi
  '';

  # After a hibernation resume zram is gone (it lives in RAM) and the disk swap
  # may be stale/inactive. Recreate them. If the disk swap is still active, leave
  # it alone so a failed hibernation that leaves the machine up doesn't discard
  # runtime swap; the next pre-hibernate resets it anyway.
  hibernatePost = pkgs.writeShellScript "hibernate-post" ''
    if ! ${pkgs.gnugrep}/bin/grep -q '^/dev/zram0' /proc/swaps 2>/dev/null; then
      ${pkgs.util-linux}/bin/mkswap /dev/zram0 >/dev/null 2>&1 || true
      ${pkgs.util-linux}/bin/swapon -p 100 /dev/zram0 2>/dev/null || true
    fi
    # Deactivate disk swap after resume — return to zram-only runtime.
    # Don't mkswap here: that would change the UUID and break resume=UUID=.
    # If the header was wiped the next pre-hibernate re-creates it with the
    # original UUID.
    ${pkgs.util-linux}/bin/swapoff /dev/nvme0n1p3 2>/dev/null || true
  '';
in
{
  # logind: hibernation triggers commented out.
  services.logind = {
    settings.Login = {
      # use the power key (LidSwitch) as hibernate, long-press as poweroff.
      # HandlePowerKey = "hibernate";
      HandlePowerKeyLongPress = "poweroff";
      # HandleLidSwitch = "hibernate";
      HandleLidSwitchExternalPower = "suspend";
    };
  };

  # Run the swap reset/prime before a hibernate and restore zram/disk swap
  # after the resume. The noctalia hibernate action and logind both land here.
  systemd.services = {
    "systemd-hibernate".serviceConfig = {
      ExecStartPre = [ hibernatePre ];
      ExecStartPost = [ hibernatePost ];
    };
    "systemd-suspend-then-hibernate".serviceConfig = {
      ExecStartPre = [ hibernatePre ];
      ExecStartPost = [ hibernatePost ];
    };
  };

  # mt7921e WiFi fails to restore after hibernate/suspend (PCI PM callback
  # returns -110 ETIMEDOUT). Unload the module before sleep and reload after
  # resume so the card comes back properly.
  environment.etc."lib/systemd/system-sleep/mt7921e-hibernate-fix" = {
    text = ''
      #!/bin/sh
      case "$1/$2" in
        pre/hibernate|pre/suspend|pre/hybrid-sleep)
          modprobe -r mt7921e 2>/dev/null || true
          ;;
        post/hibernate|post/suspend|post/hybrid-sleep)
          modprobe mt7921e 2>/dev/null || true
          ;;
      esac
    '';
    mode = "0755";
  };

  # CPU frequency governor (power-profiles-daemon is disabled, so set directly).
  powerManagement.cpuFreqGovernor = "schedutil";

  # Lenovo IdeaPad Slim 5: force the EC to max-cooling fan mode (not persisted
  # by firmware). The sysfs path is gated by ConditionPathExists so a stock
  # machine without the IDEAPAD ACPI driver simply never creates the service.
  systemd.services.ideapad-fan-max = {
    description = "Set Lenovo IdeaPad EC fan_mode to Efficient Thermal Dissipation";
    wantedBy = [ "multi-user.target" ];
    after = [ "multi-user.target" ];
    unitConfig.ConditionPathExists = [ "/sys/bus/platform/drivers/ideapad_acpi/VPC2004:00/fan_mode" ];
    script = ''
      echo 4 > /sys/bus/platform/drivers/ideapad_acpi/VPC2004:00/fan_mode
    '';
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
  };

  # AC/battery power limit service.
  systemd.services.apply-ac-power = {
    description = "Apply AC/battery tuned power limits (ryzenadj)";
    wantedBy = [ "multi-user.target" ];
    after = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${applyAcPower}";
    };
  };

  # udev: hotplug AC adapter to re-apply AC/battery power limits (ryzenadj).
  # Re-fires the ACAD rule at runtime rather than at boot only.
  services.udev.extraRules = ''
    ACTION=="change", KERNEL=="ACAD", SUBSYSTEM=="power_supply", RUN+="$${applyAcPower}"
  '';
}
