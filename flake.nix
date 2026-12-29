{
  description = "Gooberhead dotfiles";

  nixConfig = {
    extra-substituters = [
      "https://pkgs.aurorasilicon.org/nixos-aurora/cache"
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "aurora-nixos-1:ZxmPNEWsrzgXai+W+dlTE8cachb1xaatfXKK8X8go14="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.11";

    # Builds the M1's fairydust kernel (pkgs/linux-asahi). Pinned by rev so
    # `nix flake update` leaves it alone: the kernel's hash covers the whole
    # stdenv, and every nixpkgs bump would otherwise recompile it. Bump this
    # rev only together with the kernel itself.
    nixpkgs-kernel.url = "github:nixos/nixpkgs/44a91898084f46797b5fac650c7e8c9ac38c43d4";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nxasahi = {
      url = "github:Sheepheerd/nxasahi/main";

    };
    stylix = {
      url = "https://flakehub.com/f/nix-community/stylix/0.1.1223.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    artcraft.url = "github:Hy4ri/artcraft-flake";

    nix-x86-on-aarch64 = {
      url = "github:rowanG077/nix-x86-on-aarch64";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    jovian = {
      url = "github:Jovian-Experiments/Jovian-NixOS";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixgl.url = "github:guibou/nixGL";
    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix.url = "https://flakehub.com/f/ryantm/agenix/0.15.0.tar.gz";

    bank-bridge = {
      url = "github:NPontious/Bank-Bridge";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    openconnect-sso = {
      url = "github:jcszymansk/openconnect-sso";
      inputs.nixpkgs.follows = "nixpkgs-openconnect-sso";
    };
    nixpkgs-openconnect-sso.url = "github:nixos/nixpkgs/46397778ef1f73414b03ed553a3368f0e7e33c2f";

    # Aurora NixOS for novastar (modules/nixos/m1). Never make its nixpkgs or
    # apple-silicon follow ours: novastar is built from Aurora's pins
    # (nix/hosts.nix), which is what Aurora's binary cache covers.
    # channel-testing only moves once that cache is published.
    aurora.url = "github:aurora-silicon/nixos-aurora/channel-testing";

    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    godotdev-nvim = {
      url = "github:Mathijs-Bakker/godotdev.nvim";
      flake = false;
    };

    flake-parts.url = "https://flakehub.com/f/hercules-ci/flake-parts/0.1.406.tar.gz";
    systems.url = "github:nix-systems/default";
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        ./nix/hosts.nix
        ./nix/overlays.nix
        ./nix/lib.nix
        ./nix/formatter.nix
        ./nix/modules.nix
      ];
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
    };
}
