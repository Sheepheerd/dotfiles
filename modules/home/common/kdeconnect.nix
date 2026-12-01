{ lib, config, ... }:
{
  options.solarsystem.modules.kdeconnect = lib.mkEnableOption "KDE Connect daemon and tray indicator";
  config = lib.mkIf config.solarsystem.modules.kdeconnect {
    # Hyprland has no Plasma session to start kdeconnectd, so run it as a user service
    # bound to graphical-session.target (owned by UWSM on NixOS).
    services.kdeconnect = {
      enable = true;
      indicator = true;
    };
  };
}
