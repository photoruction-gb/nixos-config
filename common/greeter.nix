{ config, pkgs, ... }:
let
  greeter = pkgs.noctalia-greeter;
  # Session .desktop files (niri.desktop comes from programs.niri). The greeter
  # falls back to /usr/share when XDG_DATA_DIRS is unset, which is empty on NixOS.
  sessions = config.services.displayManager.sessionData.desktops;
in {
  # Noctalia login screen, run by greetd inside its own bundled compositor.
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.coreutils}/bin/env XDG_DATA_DIRS=${sessions}/share "
        + "${greeter}/bin/noctalia-greeter-session -- --session niri";
      user = "greeter";
    };
  };

  # No PAM tweaks needed: NixOS's greetd PAM stack includes "login", which
  # already has pam_systemd and gnome-keyring (services.gnome.gnome-keyring).

  # Puts noctalia-greeter-apply-appearance on PATH and links its polkit action,
  # so the shell's "sync appearance to greeter" can work.
  environment.systemPackages = [ greeter ];

  # State dir for synced wallpaper/palette; must be 0750 and owned by the greeter user.
  systemd.tmpfiles.rules = [
    "d /var/lib/noctalia-greeter 0750 greeter greeter -"
  ];
}
