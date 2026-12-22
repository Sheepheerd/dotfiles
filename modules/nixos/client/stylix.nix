{
  pkgs,
  self,
  inputs,
  ...
}:

{
  # Imported only by the profiles that theme with it (reduced, gaming), so the
  # stylix options exist only on those hosts
  imports = [ inputs.stylix.nixosModules.stylix ];

  config = {
    stylix = {
      base16Scheme = "${pkgs.base16-schemes}/share/themes/rose-pine.yaml";
      image = "${self}/wallpaper/dark.png";
      fonts = {

        serif = {
          package = pkgs.dejavu_fonts;
          name = "DejaVu Serif";
        };

        sansSerif = {
          package = pkgs.dejavu_fonts;
          name = "DejaVu Sans";
        };

        monospace = {
          package = pkgs.jetbrains-mono;
          name = "JetBrainsMono Nerd Font Mono";
        };

        emoji = {
          package = pkgs.noto-fonts-emoji;
          name = "Noto Color Emoji";
        };
      };
    };

  };
}
