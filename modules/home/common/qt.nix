{
  lib,
  config,
  pkgs,
  ...
}:

let
  cfg = config.solarsystem.modules.qt;

  # The bar's Theme.qml is the source of truth: its `property color` and
  # `property string` lines are read here, so Qt apps follow the bar.
  theme = lib.pipe ./quickshell/qml/Theme.qml [
    builtins.readFile
    (lib.splitString "\n")
    (map (builtins.match ''.*property (color|string) ([A-Za-z]+): "([^"]*)".*''))
    (lib.filter (m: m != null))
    (map (m: lib.nameValuePair (lib.elemAt m 1) (lib.elemAt m 2)))
    lib.listToAttrs
  ];

  # KDE wants "r,g,b"; QML writes #rrggbb or #aarrggbb, so take the last six.
  rgb =
    hex:
    let
      digits = lib.substring (lib.stringLength hex - 6) 6 hex;
      channel = i: toString (lib.fromHexString (lib.substring i 2 digits));
    in
    "${channel 0},${channel 2},${channel 4}";

  colors = background: alternate: {
    BackgroundNormal = rgb background;
    BackgroundAlternate = rgb alternate;
    DecorationFocus = rgb theme.subdued;
    DecorationHover = rgb theme.subdued;
    ForegroundNormal = rgb theme.foreground;
    ForegroundActive = rgb theme.foreground;
    ForegroundInactive = rgb theme.subdued;
    ForegroundLink = rgb theme.foreground;
    ForegroundVisited = rgb theme.subdued;
    ForegroundNegative = rgb theme.red;
    ForegroundNeutral = "246,116,0"; # Breeze's; the bar has no warning colour
    ForegroundPositive = rgb theme.green;
  };

  # QFont's ten-field form uses the old weight scale, where 50 is regular.
  font = size: "${theme.fontFamily},${toString size},-1,5,50,0,0,0,0,0";

  kdeglobals = {
    "Colors:Window" = colors theme.background theme.surface;
    "Colors:View" = colors theme.surface theme.background;
    "Colors:Header" = colors theme.background theme.surface;
    "Colors:Complementary" = colors theme.background theme.surface;
    "Colors:Button" = colors theme.surface theme.hover;
    "Colors:Tooltip" = colors theme.surface theme.hover;
    "Colors:Selection" = colors theme.hover theme.surface;
    General = {
      font = font 11;
      menuFont = font 11;
      toolBarFont = font 11;
      smallestReadableFont = font 9;
    };
    Icons.Theme = "breeze-dark";
    KDE.widgetStyle = "Breeze";
  };
in
{
  options.solarsystem.modules.qt = lib.mkEnableOption "Theme Qt and KDE apps to match the bar";

  config = lib.mkIf cfg {
    qt = {
      enable = true;
      platformTheme = {
        name = "kde";
        # The default set also pulls in systemsettings, which is no use
        # outside Plasma.
        package = pkgs.kdePackages.plasma-integration;
      };
      style = {
        name = "breeze";
        package = pkgs.kdePackages.breeze;
      };
    };

    home.packages = [
      pkgs.kdePackages.breeze-icons
      # A default in /etc/xdg rather than a ~/.config symlink, so KDE apps can
      # still write their own settings to ~/.config/kdeglobals.
      (pkgs.writeTextDir "etc/xdg/kdeglobals" (lib.generators.toINI { } kdeglobals))
    ];
  };
}
