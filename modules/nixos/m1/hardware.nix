{
  lib,
  config,
  inputs,
  pkgs,
  # self, # fairydust kernel, see below
  ...
}:

# Fairydust kernel (disabled): uncomment this let block, the `self` argument
# above, and the boot.kernelPackages block below to bring back DP alt-mode.
# let
#   # See the nixpkgs-kernel input in flake.nix: a pinned nixpkgs so updating the
#   # system's nixpkgs does not recompile the kernel.
#   kernelPkgs = import inputs.nixpkgs-kernel {
#     inherit (pkgs.stdenv.hostPlatform) system;
#   };
# in
{

  # Apple Silicon (Asahi) hardware. Imported only by the hosts that run on it,
  # so these upstream modules and their options stay off every other host.
  imports = [
    inputs.apple-silicon.nixosModules.apple-silicon-support
    inputs.nix-x86-on-aarch64.nixosModules.default
  ];

  config = {
    hardware = {

      asahi = {
        enable = true;
        setupAsahiSound = true;
        #extractPeripheralFirmware = false;

        # Build the kernel and other Asahi packages with apple-silicon's own
        # pinned nixpkgs rather than ours, so they match what upstream's CI
        # tests and nixos-apple-silicon.cachix.org serves (no local compile).
        pkgs = lib.mkForce (
          import inputs.apple-silicon.inputs.nixpkgs {
            inherit (pkgs.stdenv.hostPlatform) system;
            overlays = [ config.hardware.asahi.overlay ];
          }
        );

        # Non-redistributable firmware the Asahi installer left on the ESP.
        # A fixed-output path rather than a flake input, so hosts without
        # /boot/vendorfw can still evaluate the flake. After reinstalling or
        # updating the firmware, register it and refresh the hash with:
        #   nix-store --add-fixed --recursive sha256 /boot/vendorfw
        #   nix hash path /boot/vendorfw
        peripheralFirmwareDirectory = pkgs.requireFile {
          name = "vendorfw";
          hashMode = "recursive";
          hash = "sha256-q8+FQ6xNuzkN9C7VeStoG5MztFFxIgBs85mTkHGTuC8=";
          message = "Run: nix-store --add-fixed --recursive sha256 /boot/vendorfw";
        };
      };
      # graphics.enable = config.solarsystem.asahi;

    };

    # Asahi's experimental fairydust branch: the stock asahi kernel plus USB-C
    # DisplayPort alt-mode, wired to a single port (hpm1, the front-left one
    # on the Air). Version and source live in pkgs/linux-asahi. Drop this
    # block to go back to the stock kernel. Out-of-tree modules come from the
    # same pinned set, so they are built with the kernel's own compiler.
    # Disabled: the stock apple-silicon kernel is used instead.
    # boot.kernelPackages = lib.mkForce (
    #   kernelPkgs.linuxPackagesFor (
    #     kernelPkgs.callPackage "${self}/pkgs/linux-asahi" {
    #       _kernelPatches = config.boot.kernelPatches;
    #     }
    #   )
    # );

    # DP/HDMI audio is off by default in appledrm ("unstable"); without it
    # the DCP never starts its AV endpoint and no HDMI sound card appears.
    # Only useful with the fairydust kernel above.
    # boot.kernelParams = [ "appledrm.hdmi_audio=1" ];

    # FEX / x86-on-arm disabled for now. Uncomment the overlay and the
    # programs.x86-on-arm block below to bring it back.
    # FEX's CMakeLists passes DEPENDS to install(CODE ...), which CMake >= 4.5
    # rejects ("install CODE given unknown argument"). Drop those lines. Must
    # run before nix-x86-on-aarch64's overlay, which builds on prev.fex.
    # Remove once upstream FEX (or nix-x86-on-aarch64) fixes it.
    # nixpkgs.overlays = lib.mkBefore [
    #   (_final: prev: {
    #     fex = prev.fex.overrideAttrs (old: {
    #       postPatch = (old.postPatch or "") + ''
    #         sed -i -E '/^\s*DEPENDS guest-libs(-32)?\s*$/d' CMakeLists.txt
    #       '';
    #     });
    #   })
    # ];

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
