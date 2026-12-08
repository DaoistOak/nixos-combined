{
  config,
  pkgs,
  ...
}:
let
  stateDir = "${config.xdg.cacheHome}/hypr";
  noctaliaDir = "${config.xdg.cacheHome}/hypr";
in
{
  xdg.configFile."hypr/scripts/gamemode-toggle.sh" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash
      # Toggle GameMode + performance mode. Exactly one notification per transition.
      set -euo pipefail

      export PATH="/run/current-system/sw/bin:/run/wrappers/bin:${pkgs.coreutils}/bin:${pkgs.bash}/bin:$PATH"

      STATE_FILE="${stateDir}/gamemode-manual"
      PID_FILE="${stateDir}/gamemode-manual.pid"
      PERFORMANCE="${config.xdg.configHome}/hypr/scripts/performance-mode.sh"

      NOTIFY="${pkgs.libnotify}/bin/notify-send"
      GAMEMODED="${pkgs.gamemode}/bin/gamemoded"

      notify() {
        "$NOTIFY" "$1" "$2" || true
      }

      mkdir -p "$(dirname "$STATE_FILE")"

      # `gamemode-manual` alone is not enough: `gamemoded -r` may have exited,
      # or a previous run may have applied Noctalia/Hyprland without leaving PID
      # state. Any active marker/backup means `end`, never `start`, to avoid
      # snapshotting an already-Gaming-mode state as the original.
      if [ -f "$STATE_FILE" ] \
        || [ -f "$PID_FILE" ] \
        || [ -f "${noctaliaDir}/noctalia-settings.perf-bak" ] \
        || [ -f "${noctaliaDir}/noctalia-settings.perf-keys" ]; then
        if [ -s "$PID_FILE" ]; then
          pid="$(cat "$PID_FILE" 2>/dev/null || true)"
          if [ -n "$pid" ]; then
            kill "$pid" 2>/dev/null || true
          fi
        fi

        rm -f "$STATE_FILE" "$PID_FILE"
        "$PERFORMANCE" end || true
        notify "GameMode" "Manual gamemode stopped"
      else
        rm -f "$STATE_FILE" "$PID_FILE"

        nohup "$GAMEMODED" -r >/dev/null 2>&1 &
        echo $! > "$PID_FILE"
        touch "$STATE_FILE"

        "$PERFORMANCE" start || true
        notify "GameMode" "Manual gamemode started"
      fi
    '';
  };
}
