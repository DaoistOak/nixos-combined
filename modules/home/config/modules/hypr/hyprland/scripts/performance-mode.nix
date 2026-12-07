{
  config,
  pkgs,
  ...
}:
{
  xdg.configFile."hypr/scripts/performance-mode.sh" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash
      # Apply/restore the "performance mode" (gaps/corners/transparency/border
      # rotate/makima) profile. Invoked by GameMode's custom start/end hooks
      # (see pkgs/system-programs.nix -> programs.gamemode.settings.custom),
      # not by a Hyprland keybind anymore. Args: start | end
      set -euo pipefail

      # gamemoded forces a minimal PATH (pkexec only); restore a usable one.
      export PATH="/run/current-system/sw/bin:/run/wrappers/bin:${pkgs.coreutils}/bin:${pkgs.bash}/bin:$PATH"

      # Hyprland env may be missing when run from the gamemoded user service.
      if [ -z "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
        _his="$(ls -1 /run/user/$(id -u)/hypr 2>/dev/null | head -n1)"
        [ -n "$_his" ] && export HYPRLAND_INSTANCE_SIGNATURE="$_his"
      fi

      NOCTALIA_SETTINGS="${config.xdg.stateHome}/noctalia/settings.toml"
      NOCTALIA_BAK="${config.xdg.cacheHome}/hypr/noctalia-settings.perf-bak"

      apply_hyprland() {
        hyprctl eval 'hl.config({
          general = { gaps_in = 0, gaps_out = 0 },
          decoration = {
            rounding = 0,
            active_opacity = 1,
            inactive_opacity = 1,
            shadow = { enabled = false },
          },
          animations = { enabled = false },
        })'
        hyprctl eval 'hyprTrans.force(false)'
      }

      restore_hyprland() {
        hyprctl eval 'hl.config({
          general = { gaps_in = 8, gaps_out = 16 },
          decoration = {
            rounding = 14,
            active_opacity = 1,
            inactive_opacity = 1,
            shadow = { enabled = true },
          },
          animations = { enabled = true },
        })'
        hyprctl eval 'hyprTrans.force(hyprTrans.get())'
      }

      apply_noctalia() {
        [ -f "$NOCTALIA_SETTINGS" ] || return 0
        mkdir -p "$(dirname "$NOCTALIA_BAK")"
        # Never replace an existing backup with an already-Gaming-mode snapshot.
        # Re-entering `start` would otherwise make `end` restore zeros instead of
        # the original corner radii/opacity. Conversely, refresh a stale backup
        # when currently settings are not Gaming mode applied to that backup.
        local check check_current tmp
        check="$(mktemp)"
        check_current="$(mktemp)"
        tmp="$(mktemp)"
        if [ -f "$NOCTALIA_BAK" ]; then
          ${pkgs.gawk}/bin/awk -f ${./src/noctalia-gaming-transform.awk} "$NOCTALIA_BAK" > "$check"
          ${pkgs.gawk}/bin/awk -f ${./src/noctalia-gaming-transform.awk} "$NOCTALIA_SETTINGS" > "$check_current"
          if ! cmp -s "$check" "$check_current"; then
            cp "$NOCTALIA_SETTINGS" "$NOCTALIA_BAK"
          fi
        else
          cp "$NOCTALIA_SETTINGS" "$NOCTALIA_BAK"
        fi
        rm -f "$check" "$check_current"
        ${pkgs.gawk}/bin/awk -f ${./src/noctalia-gaming-transform.awk} "$NOCTALIA_SETTINGS" > "$tmp"
        cp "$tmp" "$NOCTALIA_SETTINGS"
        rm -f "$tmp"
      }

      restore_noctalia() {
        [ -f "$NOCTALIA_BAK" ] || return 0
        cp "$NOCTALIA_BAK" "$NOCTALIA_SETTINGS"
        rm -f "$NOCTALIA_BAK"
      }

      case "''${1:-}" in
        start)
          if ! apply_hyprland; then
            echo "apply_hyprland failed; applying Noctalia anyway" >&2
          fi
          if ! apply_noctalia; then
            echo "apply_noctalia failed" >&2
          fi
          "${config.xdg.configHome}/hypr/scripts/border-rotate.sh" off
          systemctl --user stop makima.service || true
          ${pkgs.libnotify}/bin/notify-send -i security-high "Performance mode" "Transparency, gaps and corners disabled; makima off"
          ;;
        end)
          if ! restore_hyprland; then
            echo "restore_hyprland failed; restoring Noctalia anyway" >&2
          fi
          if ! restore_noctalia; then
            echo "restore_noctalia failed" >&2
          fi
          "${config.xdg.configHome}/hypr/scripts/border-rotate.sh" on
          systemctl --user start makima.service || true
          ${pkgs.libnotify}/bin/notify-send "Performance mode" "Desktop profile restored; makima on"
          ;;
        *)
          echo "usage: $0 {start|end}" >&2
          exit 2
          ;;
      esac
    '';
  };
}
