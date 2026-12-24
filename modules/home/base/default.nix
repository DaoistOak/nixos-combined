{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  themeMod = import ../config/themes/colors/_themes.nix { inherit lib; };
  themeSel = themeMod.readSelection ../config/themes/colors/src/selection;
  catppuccinAccent =
    if themeMod.themes.catppuccin.flavors.macchiato.accents ? ${themeSel.accentName} then
      themeSel.accentName
    else
      "mauve";
in
{
  # The hermes-agent flake ships a Home Manager module that installs the CLI
  # and runs the gateway/backend as user services. It lives outside the
  # auto-discovered tree, so it is imported here like the other flake inputs.
  imports = [
    inputs.hermes-agent.homeManagerModules.default
  ];

  # Every .nix under modules/home is auto-discovered by import-tree (wired in
  # modules/system/hosts/_Lingnao.nix), so app modules must NOT be listed here.
  # Only modules that live outside that tree are listed: flake inputs.
  home.username = config.var.username;
  home.homeDirectory = "/home/${config.var.username}";
  gtk.enable = true;
  stylix.targets.gtk.extraCss = ''
    @import url("noctalia.css");
  '';
  qt.enable = true;
  home.stateVersion = "26.05";
  home.pointerCursor.enable = true;
  wayland.windowManager.hyprland.configType = "lua";

  catppuccin = {
    enable = themeSel.themeName == "catppuccin";
    autoEnable = true;
    flavor =
      if builtins.hasAttr themeSel.flavorName themeMod.themes.catppuccin.flavors then
        themeSel.flavorName
      else
        "macchiato";
    accent = catppuccinAccent;
    kitty.enable = false;
    alacritty.enable = false;
    wezterm.enable = false;
    ghostty.enable = false;
    tmux.enable = false;
    # nvim is themed from the tracked selection too, but through the base16
    # palette in lua/theme.lua (so `theme set` can recolor it live) instead of
    # a generated `colorscheme catppuccin` line in init.lua.
    nvim.enable = false;
  };

  xdg.configFile."gtk-3.0/gtk.css".force = true;
  xdg.configFile."hypr/hyprlock.conf".force = true;
  xdg.configFile."gtk-4.0/gtk.css".force = true;

  # Some cursor packages (e.g. Catppuccin) ship a lower-cased icon directory;
  # override Home Manager's `share/icons/<name>` source accordingly.
  xdg.dataFile."icons/${config.home.pointerCursor.name}".source =
    lib.mkForce "${config.home.pointerCursor.package}/share/icons/${lib.toLower config.home.pointerCursor.name}";

  # stylix writes ~/.local/share/flatpak/overrides/global for flatpak theming;
  # a real file already exists there (Wayland/sockets+DRI override), so merge
  # both into the managed file instead of clobbering it.
  xdg.dataFile."flatpak/overrides/global".text = lib.mkForce ''
    [Context]
    sockets=inherit-wayland-socket;system-bus;session-bus;wayland
    devices=all;dri
    features=per-app-dev-shm;bluetooth
    filesystems=${config.home.homeDirectory}/.themes/adw-gtk3:ro

    [Environment]
    GTK_THEME=adw-gtk3
    TZ=Asia/Kathmandu
  '';
  xdg.dataFile."flatpak/overrides/global".force = true;
  home.sessionVariables = {
    # Plasma/KDE QML apps (krunner, systemsettings, the wallpaper KCM, …)
    # resolve their QtQuick Controls style through the platform theme. Forcing
    # qt6ct here made them read qt6ct's kvantum widget style and fail with
    # `module "kvantum" is not installed`, crashing every Kirigami app.
    # plasma-integration's "kde" theme is the correct choice in a Plasma
    # session and still honours kdeglobals/Qt_STYLE_OVERRIDE on Hyprland.
    QT_QPA_PLATFORMTHEME = lib.mkForce "kde";
    QT_STYLE_OVERRIDE = lib.mkForce "kvantum";
    FLAKE_DIR = config.var.configDirectory;
  };

  # `qt.platformTheme.name` (stylix pins it to `qtct` → `qt5ct`) and emits it
  # into systemd.user.sessionVariables, which is the environment Plasma's
  # systemd-activated apps (plasma-krunner.service, app-systemsettings@…,
  # the wallpaper KCM, …) actually inherit. Override it here as well, otherwise
  # those units keep the broken qt5ct theme even though the shell env is fixed.
  systemd.user.sessionVariables.QT_QPA_PLATFORMTHEME = lib.mkForce "kde";

  xdg.configFile.".gtkrc-2.0" = {
    force = true;
    text = "# Default GTK RC-2.0 Configuration\n";
  };

  xresources.path = "${config.xdg.configHome}/X11/xresources";
  home.pointerCursor.dotIcons.enable = false;

  programs.home-manager.enable = true;

  programs.devenv = {
    enable = true;
    enableZshIntegration = true;
  };

  systemd.user.startServices = true;
  home.file.".config/wget/wgetrc" = {
    text = ''
      hsts-file = ${config.home.homeDirectory}/.local/share/wget-hsts
    '';
  };

  # Hermes: use the flake input's Home Manager module instead of dropping the
  # package into user-packages.nix. That installs the CLI and manages the
  # gateway as a user service, so it survives logout/reboot and keeps
  # config/state under Nix management. hermesHome is the real state directory
  # (~/.hermes is a symlink to it); the module writes config.yaml/.env there
  # and marks it managed.
  programs.hermes-agent = {
    enable = true;
  };

  services.hermes-agent = {
    enable = true;
    gateway.enable = true;
    hermesHome = "${config.home.homeDirectory}/.local/share/hermes";
  };
}
