{
  imports = [
    ./boot.nix
    ./home-manager.nix
    ./settings.nix
    ./sharedsetup.nix
    ./time.nix
    ./users.nix
    ./zram.nix
    # Host facts (isLaptop, mainUser, ...), declared on the home-manager side too
    ../../home/common/sharedsetup.nix
  ];
}
