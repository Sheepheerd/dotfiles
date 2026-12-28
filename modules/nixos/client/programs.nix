{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:

let
  cfg = config.solarsystem.modules;
in
{
  options.solarsystem.modules = {
    programs = lib.mkEnableOption "Enable small program modules config";
  };

  config = lib.mkIf cfg.programs {
    services.gvfs.enable = true; # Mount, trash, and other functionalities
    services.tumbler.enable = true; # Thumbnail support for images

    environment.systemPackages = with pkgs; [
      thunar-archive-plugin
      thunar-volman
      inputs.claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default

    ];
    programs = {
      thunar.enable = true;
      dconf.enable = true;
      nix-ld.enable = true;
    };

  };
}
