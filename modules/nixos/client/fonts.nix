{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.solarsystem.fonts;
in
{
  options.solarsystem.fonts = {
    enable = lib.mkEnableOption "Enable custom fonts configuration";

    fontPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = with pkgs; [
        corefonts

        noto-fonts
        liberation_ttf
        nerd-fonts.jetbrains-mono
        nerd-fonts.caskaydia-cove
        # jetbrains-mono
        nerd-font-patcher
        noto-fonts-color-emoji
        (google-fonts.override {
          fonts = [
            "PatrickHand"
            "ArchitectsDaughter"
          ];
        })
      ];
      description = "List of font packages to install";
    };

    fontDirEnable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable fontDir for additional font loading";
    };
  };

  config = lib.mkIf cfg.enable {
    fonts = {
      packages = cfg.fontPackages;
      fontDir.enable = cfg.fontDirEnable;
    };
  };
}
