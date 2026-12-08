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
      NOCTALIA_KEYS_BAK="${config.xdg.cacheHome}/hypr/noctalia-settings.perf-keys"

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

      noctalia_set() {
        noctalia msg config-set "$1" "$2" >/dev/null
      }

      noctalia_bar_names() {
        local order
        order="$(noctalia msg config-get bar.order 2>/dev/null || printf '[]')"
        printf '%s\n' "$order" | tr "'" '"' | jq -r '.[]?' 2>/dev/null || true
      }

      noctalia_gaming_keys() {
        local bar key
        local bar_names=()
        mapfile -t bar_names < <(noctalia_bar_names)
        if [ "''${#bar_names[@]}" -eq 0 ]; then bar_names=(default); fi

        for bar in "''${bar_names[@]}"; do
          for key in \
            background_opacity \
            radius \
            radius_top_left \
            radius_top_right \
            radius_bottom_left \
            radius_bottom_right \
            concave_edge_corners; do
            printf 'bar.%s.%s\n' "$bar" "$key"
          done
        done

        for key in \
          background_opacity \
          radius \
          radius_top_left \
          radius_top_right \
          radius_bottom_left \
          radius_bottom_right \
          concave_edge_corners; do
          printf 'dock.%s\n' "$key"
        done

        printf '%s\n' \
          notification.background_opacity \
          osd.background_opacity \
          shell.screen_corners.enabled
      }

      noctalia_save_gaming_originals() {
        local output=$1 key value
        mkdir -p "$(dirname "$output")"
        : > "$output"
        while IFS= read -r key; do
          if value="$(noctalia msg config-get "$key")"; then
            printf '%s\t%s\n' "$key" "$value" >> "$output"
          else
            echo "failed to read Noctalia key $key" >&2
            return 1
          fi
        done < <(noctalia_gaming_keys)
      }

      noctalia_apply_gaming() {
        local key
        while IFS= read -r key; do
          case "$key" in
            *.background_opacity)
              noctalia_set "$key" 1.0
              ;;
            *.radius | *.radius_top_left | *.radius_top_right | *.radius_bottom_left | *.radius_bottom_right)
              noctalia_set "$key" 0
              ;;
            *.concave_edge_corners | shell.screen_corners.enabled)
              noctalia_set "$key" false
              ;;
            *)
              echo "unknown Noctalia Gaming key $key" >&2
              return 1
              ;;
          esac
        done < <(noctalia_gaming_keys)
      }

      noctalia_restore_gaming() {
        local input=$1 key value
        [ -f "$input" ] || return 0
        while IFS=$'\t' read -r key value; do
          [ -n "$key" ] || continue
          noctalia_set "$key" "$value"
        done < "$input"
      }

      apply_noctalia() {
        [ -f "$NOCTALIA_SETTINGS" ] || return 0
        mkdir -p "$(dirname "$NOCTALIA_BAK")"
        if [ ! -f "$NOCTALIA_KEYS_BAK" ]; then
          noctalia_save_gaming_originals "$NOCTALIA_KEYS_BAK"
        fi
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
        noctalia_apply_gaming
      }

      restore_noctalia() {
        [ -f "$NOCTALIA_BAK" ] || return 0
        cp "$NOCTALIA_BAK" "$NOCTALIA_SETTINGS"
        if [ -f "$NOCTALIA_KEYS_BAK" ]; then
          noctalia_restore_gaming "$NOCTALIA_KEYS_BAK"
          rm -f "$NOCTALIA_KEYS_BAK"
        fi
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
