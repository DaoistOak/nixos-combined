{ pkgs, inputs, ... }:

with pkgs;
[
  android-tools
  atuin
  avizo
  awww
  chafa
  cliphist
  copilot-language-server
  flameshot
  gpu-screen-recorder
  inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.default
  hypridle
  # hyprlandGuiutils  # disabled: hyprtoolkit build fails (needs hyprutils >=0.14.2, pinned is 0.14.0)
  # hyprlandGuiutils
  hyprlock
  hyprnome

  hyprpicker
  hyprpolkitagent
  hyprprop
  hyprshot
  hyprsunset
  hyprwhspr-rs
  jrnl
  jujutsu
  kdePackages.qqc2-desktop-style
  kdePackages.qtstyleplugin-kvantum
  klassy
  mew
  neovide
  pay-respects
  qdirstat
  quickshell
  socat
  hyprland-guiutils
  rPackages.metropolis

  # VHDL simulation + waveform viewing (ENEX 302 Embedded Systems)
  ghdl
  gtkwave
]
