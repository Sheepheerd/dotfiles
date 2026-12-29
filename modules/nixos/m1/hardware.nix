{
  config,
  inputs,
  ...
}:

{
  # Apple Silicon hardware through Aurora NixOS. Imported only by the hosts
  # that run on it, so these upstream modules and their options stay off every
  # other host. This is upstream's "existing system" setup:
  # https://github.com/aurora-silicon/nixos-aurora/blob/main/docs/modules.md#existing-system
  # The host must also be built from Aurora's nixpkgs (hostNixpkgs in
  # nix/hosts.nix).
  imports = [
    inputs.aurora.inputs.apple-silicon.nixosModules.default
    inputs.aurora.nixosModules.default
    # Checked Stage 2 (m1n1/boot.bin) updates and the aurora-update command
    inputs.aurora.nixosModules.installed
    inputs.nix-x86-on-aarch64.nixosModules.default
  ];

  config = {
    nixpkgs.overlays = [
      inputs.aurora.inputs.apple-silicon.overlays.default
      inputs.aurora.overlays.default
    ];

    # Peripheral firmware needs no configuration: Aurora reads
    # vendorfw/firmware.cpio from the ESP at boot.
    aurora = {
      # No Aurora desktop or greeter; the profiles bring their own
      desktop = "minimal";
      # Aurora otherwise leaves sshd stopped until it is started by hand
      openssh.startAtBoot = config.solarsystem.modules.server.ssh;
      # What `sudo aurora-update` updates and switches to
      update.flake = "${
        config.users.users.${config.solarsystem.mainUser}.home
      }/.dotfiles#${config.networking.hostName}";
    };

    # FEX / x86-on-arm is disabled for now.
    # programs.x86-on-arm = {
    #   enable = true;
    #   steam.enable = true; # Optional desktop application
    #   wine.enable = true; # Optional Wine launcher
    # };

    # FIXME
    boot.extraModulePackages = with config.boot.kernelPackages; [
      v4l2loopback
    ];
    boot.extraModprobeConfig = ''
      options v4l2loopback devices=1 video_nr=1 card_label="OBS Cam" exclusive_caps=1
    '';
    security.polkit.enable = true;
  };
}
