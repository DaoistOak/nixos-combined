{
  description = "Dendritic NixOS configuration for zeph on Lingnao";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    import-tree.url = "github:denful/import-tree";
    zen-browser.url = "github:youwen5/zen-browser-flake";
    nur.url = "github:nix-community/NUR";
    hermes-agent = {
      url = "github:NousResearch/hermes-agent";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    catppuccin.url = "github:catppuccin/nix";
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprland = {
      # v0.57.2 (11cbc6c5). Revs below must move together with
      # hypr-dynamic-cursors: the plugin pins an exact compositor commit, so a
      # mismatched pair fails at load with "version mismatch!".
      url = "github:hyprwm/Hyprland/11cbc6c577b84ffb1edf4df3fc5b6128c3ae6947";

      # nixpkgs override (glaze). Hyprland's CMakeLists falls back to
      # FetchContent when glaze is not found, which would otherwise require
      # network access in the sandbox. nixpkgs' own hyprland package works
      # around this with a postPatch, but that only helps the nixpkgs package:
      # the plugin flakes (hypr-dynamic-cursors, hyprland-scroll-overview) build
      # their OWN copy of Hyprland for its headers, and no downstream override
      # reaches those. Pinning the input's nixpkgs instead fixes it at the
      # source for every consumer, and drops the postPatch entirely.
      # 61b7c44c ships glaze 7.9.0, which satisfies Hyprland's constraint;
      # scratch builds against v0.57.2 passed with this pin.
      inputs.nixpkgs.url = "github:NixOS/nixpkgs/61b7c44c4073f0b827768aff0049561b5110ea5a";
    };

    # hyprland-guiutils: Hyprland GUI utilities (successor to hyprland-qtutils).
    # Built against the flake Hyprland dev output with deps from the
    # hyprland-packages overlay (matches how hyprwinwrap / hypr-edgehover are
    # built). Available as pkgs.hyprland-guiutils for downstream packages
    # (e.g. hypridle + custom tools that link against it).
    hyprland-guiutils = {
      url = "github:hyprwm/hyprland-guiutils/d038577531e3ab6646b13a82d17e610be34c30cc";
      # Pinned ahead of the main HEAD so a bump to a post-v0.57.x revision
      # cannot silently change the ABI of the C libs we link against.
      # Bump together with the pinned Hyprland rev + hyprwinwrap/hypr-edgehover
      # revs if the Hyprland ecosystem API changes.
      flake = true;
    };
    lazyvim = {
      # LazyVim home-manager module (programs.lazyvim). Plugin versions come
      # from nixpkgs; LazyVim itself is the nixpkgs vimPlugins.LazyVim package.
      url = "github:pfassina/lazyvim-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Neovim plugin, not packaged in nixpkgs and pure Lua, so the checkout is
    # its own package and no build step is needed. Provides <leader>r's
    # language -> command resolution; see modules/home/config/modules/nvim.
    cook = {
      url = "github:07CalC/cook.nvim";
      flake = false;
    };
    pixie-sddm.url = "github:xCaptaiN09/pixie-sddm";
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hypr-dynamic-cursors = {
      # 2749c9d (remote main). Switch together with Hyprland; the plugin checks
      # the exact compositor commit hash at load time. Matched-set build and
      # `nm` symbol checks passed for Hyprland v0.57.2; runtime is untested.
      url = "github:VirtCode/hypr-dynamic-cursors/2749c9d2c4377a3bb8d37bb3358c7f11fb77f2d2";
      inputs.hyprland.follows = "hyprland";
    };
    hyprland-scroll-overview = {
      # new-release branch, Hyprland v0.57.2 `update-0.57` source compatibility.
      # a8dcca6. Matched-set build + `nm` checks passed; runtime is untested.
      url = "github:yayuuu/hyprland-scroll-overview/a8dcca6fe3ddc2164774cb6925bc67c0b974a78f";
      inputs.hyprland.follows = "hyprland";
    };
    # No flake upstream; plain source, packaged manually in pkgs/hyprwinwrap.nix
    hyprwinwrap = {
      # 60d8a8a, `0.57`. hyprpm.toml maps Hyprland v0.57.0/1/2 to this rev.
      url = "github:gen3vra/hyprwinwrap/60d8a8a33e468efdf210d4d05b7e82979bea819b";
      flake = false;
    };
    # No flake in this repo; plain source, packaged manually in pkgs/hypr-edgehover.nix
    hypr-edgehover = {
      # 5f8f033, `v0.1.1-v0.57.2`; release targets Hyprland v0.57.2.
      # Requires libeis-1.0 (nixpkgs `libei`); see pkgs/hypr-edgehover.nix.
      url = "github:gfhdhytghd/hypr-edgehover/5f8f03393df197bdce3143cfecdced21a185a321";
      flake = false;
    };
    preload-ng.url = "github:miguel-b-p/preload-ng";
    nixos-loading-plymouth.url = "github:qboileau/nixos-load-plymouth";
  };

  outputs =
    inputs@{ flake-parts, import-tree, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];
      imports = [
        (import-tree ./flake-parts)
      ]
      ++ [
        ./modules/system/hosts/_Lingnao.nix
        inputs.home-manager.flakeModules.home-manager
      ];
    };
}
