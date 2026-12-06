{
  config,
  lib,
  pkgs,
  ...
}:

{
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "systemctl --user restart hypr-session-save.service; noctalia msg session lock";
        before_sleep_cmd = "systemctl --user restart hypr-session-save.service; loginctl lock-session;";
        after_sleep_cmd = "hyprctl dispatch \"hl.dsp.dpms({ action = 'on' })\"";
        ignore_dbus_inhibit = false;
      };

      listener = [
        {
          timeout = 150; # 2.5 minutes
          on-timeout = "brightnessctl -s set 10";
          on-resume = "brightnessctl -r";
          condition_cmd = "${config.home.homeDirectory}/.config/hypr/scripts/media-idle-check.sh";
          condition_retry = 30;
        }
        {
          timeout = 300; # 5 minutes
          on-timeout = "loginctl lock-session";
          condition_cmd = "${config.home.homeDirectory}/.config/hypr/scripts/media-idle-check.sh";
          condition_retry = 30;
        }
        {
          timeout = 330; # 5.5 minutes
          on-timeout = "hyprctl dispatch \"hl.dsp.dpms({ action = 'off' })\"";
          on-resume = "hyprctl dispatch \"hl.dsp.dpms({ action = 'on' })\"";
          condition_cmd = "${config.home.homeDirectory}/.config/hypr/scripts/media-idle-check.sh";
          condition_retry = 30;
        }
        # hibernation on idle timeout commented out
        # {
        #   timeout = 1800; # 30 minutes
        #   on-timeout = "systemctl hibernate";
        #   condition_cmd = "${config.home.homeDirectory}/.config/hypr/scripts/media-idle-check.sh";
        #   condition_retry = 30;
        # }
      ];
    };
  };
}
