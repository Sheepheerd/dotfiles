{
  lib,
  config,
  pkgs,
  ...
}:

let
  cfg = config.solarsystem.modules.gtk;
in
{
  options.solarsystem.modules.gtk = lib.mkEnableOption "Enable the dark GTK theme";

  config = lib.mkIf cfg {
    gtk = {
      enable = true;
      colorScheme = "dark";
      # libadwaita's look for GTK 3; GTK 4 apps already have it.
      theme.package = pkgs.adw-gtk3;
      theme.name = "adw-gtk3-dark";
      gtk4.theme = null;
    };

    home.pointerCursor = {
      enable = true;
      package = pkgs.dracula-theme;
      name = "Dracula-cursors";
      size = 24;
      gtk.enable = true;
    };
  };
}
