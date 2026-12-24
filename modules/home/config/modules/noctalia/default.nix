{
  config,
  inputs,
  pkgs,
  ...
}:

{
  # settings/*.nix and scripts/*.nix are auto-discovered by import-tree (see
  # modules/system/hosts/_Lingnao.nix) -- they must NOT be listed here.
  imports = [
    inputs.noctalia.homeModules.default
  ];

  programs.noctalia = {
    enable = true;
    # Default noctalia package (stale shadow-offset-blur patch backed up to
    # .bak); patch no longer applied.
    package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };

}
