{
  lib,
  minimal,
  ...
}:
let
  mainUser = "sheep";
  # primaryUser = config.solarsystem.mainUser;
  sharedOptions = {
    inherit mainUser;
    isLaptop = true;
    isNixos = true;
    isLinux = true;
    modules.kdeconnect = true;
    sharescreen = "eDP-1";
  };
in
{

  imports = [
    ./hardware-configuration.nix
    ../../../modules/nixos/m1
    (if minimal then ../../../profiles/nixos/minimal else ../../../profiles/nixos/reduced)
  ];

  # Never bump this: it is the release this host's stateful data follows, not
  # the NixOS version it runs. Per host, so one host's change can't move another.
  system.stateVersion = "26.05";

  # The Aurora Installer's layout: GRUB, an ext4 /boot and the ESP at /boot/efi.
  # Aurora enables GRUB when systemd-boot is off.
  boot.loader = {
    systemd-boot.enable = lib.mkForce false;
    efi.efiSysMountPoint = "/boot/efi";
  };

  networking = {
    hostName = "novastar";
  };

  nix = {

    # Aurora's module adds its own cache
    settings = {
      extra-substituters = [
        "https://nix-community.cachix.org"
      ];
      extra-trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };

    distributedBuilds = true;

    buildMachines = [
      {
        hostName = "solis";
        # nix-daemon connects as root, which has no key of its own
        sshUser = "sheep";
        sshKey = "/home/sheep/.ssh/id_rsa";

        systems = [ "x86_64-linux" ];

        protocol = "ssh-ng";
        maxJobs = 16;
        speedFactor = 2;
        supportedFeatures = [
          "nixos-test"
          "benchmark"
          "big-parallel"
          "kvm"
        ];
      }
    ];
  };

  programs.ssh.knownHosts.solis.publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE/nhkvST55B5vzLLiHK3kof50GTUjskIp/bmw5+vZGU";

  nixpkgs.config.allowUnfree = true;

  solarsystem = lib.mkMerge [
    {
      hasBluetooth = true;
      modules.ai = true;
      # modules.minecraft = true;
      modules.youtube = false;

    }
    sharedOptions
  ];

  home-manager.users."${mainUser}" = {
    imports = [
      (if minimal then ../../../profiles/home/minimal else ../../../profiles/home/reduced)
      ../../../profiles/home/nixvim
    ];
    home.stateVersion = "25.11";
    solarsystem = sharedOptions;
  };
}
