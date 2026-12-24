{
  config,
  pkgs,
  lib,
  ...
}:
{
  powerManagement.powertop.enable = true;
  systemd.services.powertop.wantedBy = lib.mkForce [ ];
  systemd.services.powertop-bg = {
    description = "Apply powertop auto-tune (non-blocking)";
    wantedBy = [ "multi-user.target" ];
    after = [ "multi-user.target" ];
    serviceConfig = {
      # Type=simple (not oneshot): multi-user still starts this asynchronously,
      # but the unit stays active while powertop runs, so systemd does not
      # cgroup-kill it mid-calibration (the old `oneshot + &` exited instantly
      # and orphaned powertop into a killed cgroup — it never applied anything,
      # nmi_watchdog stayed 1). powertop then stomps the udev USB power rules
      # (every device -> control=auto), so re-fire the usb add rules
      # afterwards to re-apply the exemptions in hardware/default.nix.
      Type = "simple";
      ExecStart = "${pkgs.bash}/bin/bash -c '${pkgs.coreutils}/bin/timeout 300 ${pkgs.powertop}/bin/powertop --auto-tune; ${pkgs.systemd}/bin/udevadm trigger --action=add --subsystem-match=usb'";
    };
  };

  security.pam.services.passwd.text = ''
    auth [success=1 default=ignore] pam_fprintd.so
    auth [success=ok default=die] pam_unix.so try_first_pass
    account required pam_unix.so
    password sufficient pam_unix.so yescrypt
    session required pam_env.so conffile=/etc/pam/environment readenv=0
    session required pam_unix.so
    session required pam_limits.so conf=${pkgs.pam}/etc/security/limits.conf
  '';

  # Require BOTH fingerprint and password for login (SDDM uses the `login`
  # stack). Disable empty-password login as well.
  security.pam.services.login.allowNullPassword = lib.mkForce false;
  security.pam.services.login.rules.auth.fprintd.control = lib.mkForce "required";
  security.pam.services.login.rules.auth.unix.control = lib.mkForce "required";
  security.pam.services.login.rules.auth.deny.control = lib.mkForce "optional";

  services = {
    avahi = {
      enable = true;
      nssmdns4 = true;
      nssmdns6 = true;
    };

    auto-cpufreq = {
      enable = true;
      settings = {
        battery = {
          governor = "powersave";
          turbo = "never";
          energy_performance_bias = "powersave";
        };
        charger = {
          governor = "performance";
          turbo = "auto";
          energy_performance_bias = "performance";
        };
      };
    };

    btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
    };

    flatpak.enable = true;
    fstrim.enable = true;
    fprintd.enable = true;
    fwupd.enable = true;
    gpm.enable = true;
    gvfs.enable = true;
    lact.enable = true;
    ollama.enable = true;
    openssh.enable = true;

    syncthing = {
      enable = true;
      user = config.var.username;
      dataDir = "/home/${config.var.username}/Sync";
      configDir = "/home/${config.var.username}/.config/syncthing";
    };

    power-profiles-daemon.enable = false;
    printing.enable = true;
    upower.enable = true;

    # GC paths are dropped).
    # preload-ng disabled: it crashes with SIGSEGV hourly (as root, PID 1
    # cgroup) and has done so for months — it never actually preloads anything
    # while in this state. Re-enable once upstream fixes the predict_ppm
    # NULL-deref in preload_prophet_predict.
    preload-ng = {
      enable = false;
    };

    resolved.enable = true;

    tlp = {
      enable = false;
      settings = {
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
        CPU_SCALING_GOVERNOR_ON_AC = "performance";
        CPU_ENERGY_PERF_POLICY_ON_BAT = "powersave";
        CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
        CPU_BOOST_ON_BAT = 0;
        CPU_BOOST_ON_AC = 1;
        WIFI_PWR_ON_BAT = "on";
        RUNTIME_PM_ON_BAT = "auto";
        DEVICES_TO_DISABLE_ON_BAT_NOT_IN_USE = "bluetooth wifi wwan";
        DEVICES_TO_ENABLE_ON_AC = "wifi wwan";
      };
    };

    xserver.xkb = {
      layout = "us";
      variant = "";
    };
  };

  networking.networkmanager.wifi.powersave = true;

  systemd.services.NetworkManager-wait-online.enable = false;
}
