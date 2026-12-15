{ config, lib, ... }:

let
  cfg = config.solarsystem.modules;
in
{
  options.solarsystem.modules = {
    udev = lib.mkEnableOption "Enable udev service";

  };

  config = lib.mkIf cfg.udev {
    services.udev.extraRules = ''

      SUBSYSTEM=="usb", ATTRS{idVendor}=="057e", ATTRS{idProduct}=="3000", GROUP="plugdev", MODE="0666"    
    '';
  };
}
