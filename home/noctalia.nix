{ config, ... }:
let
  wallpaperPath = "${config.home.homeDirectory}/Pictures/Wallpapers/PhotoructionDesktopPicture.png";
in {
  # noctalia is a native C++/OpenGL-ES Wayland shell (Beta upstream, see
  # memory: noctalia_v5_trial). Its home-manager module writes a single
  # ~/.config/noctalia/config.toml; settings changed via the settings UI are
  # written to an app-writable overrides sidecar at
  # ~/.local/state/noctalia/settings.toml, which always wins over this file
  # at runtime (see memory: noctalia_shell_settings_persistence). The
  # bar/dock toggles below were synced from that sidecar (2026-08-19) to keep
  # this file matching what's actually running. The lockscreen/idle settings
  # are authored here (2026-12-03, replacing hyprlock/hypridle); the sidecar
  # still carries its own [lockscreen] enabled key, so if it drifts from this
  # file, re-align it with `noctalia msg config-set lockscreen.enabled true`.
  programs.noctalia = {
    enable = true;
    settings = {
      dock.enabled = false;
      # Native lock screen (replaces hyprlock). Authenticates through the PAM
      # "login" service. lock_before_suspend makes noctalia take a logind
      # sleep-delay inhibitor and lock on PrepareForSleep (lid close,
      # systemctl suspend), replacing hypridle's before_sleep_cmd.
      # `loginctl lock-session` is also routed to this lock screen.
      lockscreen = {
        enabled = true;
        lock_before_suspend = true;
        transition = [ "honeycomb" ];
        transition_duration = 700;
      };
      # Native idle service (replaces hypridle). Uses ext_idle_notifier_v1 and
      # honours Wayland idle inhibitors plus org.freedesktop.ScreenSaver D-Bus
      # inhibits (browser video playback). screen_off powers monitors back on
      # by itself on activity, via niri's native output backend.
      idle = {
        behavior_order = [ "lock" "screen-off" "suspend" ];
        behavior = {
          lock = {
            enabled = true;
            timeout = 900;
            action = "lock";
          };
          screen-off = {
            enabled = true;
            timeout = 1200;
            action = "screen_off";
          };
          suspend = {
            enabled = true;
            timeout = 3600;
            action = "lock_and_suspend";
          };
        };
      };
      bar.main = {
        capsule = false;
        start = [ "sysmon" "workspaces" ];
        center = [ "active_window" ];
        end = [
          "tray"
          "notifications"
          "volume"
          "brightness"
          "battery"
          "network"
          "bluetooth"
          "control-center"
          "clock"
          "session"
        ];
      };
      # noctalia's "sysmon" widget shows exactly one `stat` per instance
      # (configured globally per widget type via [widget.sysmon], not
      # per-instance) — cpu_usage was picked as the single stat to show.
      widget = {
        tray.pinned = [ "Bluetooth*" ];
        clock.format = "{:%H:%M}";
        battery = {
          show_label = true;
          label_content = "percent";
        };
        sysmon.stat = "cpu_usage";
      };
      theme = {
        source = "builtin";
        builtin = "Catppuccin";
      };
      shell.corner_radius_scale = 0.2;
      wallpaper.default.path = wallpaperPath;
    };
  };
}
