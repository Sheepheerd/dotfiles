_: {
  flake = {
    # The modules expect the specialArgs nix/hosts.nix passes (inputs, self)
    nixosModules.default = ../modules/nixos;
    homeModules.default = ../modules/home;
  };
}
