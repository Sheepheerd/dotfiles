{ lib, config, ... }:
{
  options.solarsystem.modules.kdeconnect = lib.mkEnableOption "KDE Connect (phone integration)";
  config = lib.mkIf config.solarsystem.modules.kdeconnect {
    # Installs kdeconnect-kde and opens TCP/UDP 1714-1764 for discovery and transfers.
    programs.kdeconnect.enable = true;
  };
}
