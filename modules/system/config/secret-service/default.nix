{ config, pkgs, lib, ... }:

{
  # KeePassXC as the Secret Service provider (org.freedesktop.secrets).
  # Runs as a systemd user service so the secret service daemon is available
  # for the entire graphical session, independent of the Hyprland startup hook.
  # KeePassXC registers org.freedesktop.secrets on the session D-Bus when
  # running, so libsecret clients (browsers, git-credential, …) find it
  # automatically once an unlocked database is open.
  systemd.user.services.keepassxc = {
    description = "KeePassXC secret service daemon";
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.keepassxc}/bin/keepassxc";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };
}
