{
  # The quickshell bar reads the battery through UPower and hides the module
  # when no laptop battery shows up, so desktops never need this.
  services.upower.enable = true;
}
