{
  self,
  ...
}:
let
  mainUser = "sheep";
  sharedOptions = {
    inherit mainUser;
    isLaptop = false;
    isNixos = false;
    isLinux = true;
  };
in
{

  imports = [
    "${self}/modules/home"
    ../../../profiles/home/reduced
  ];

  nixpkgs = {
    # overlays = [ outputs.overlays.default ];
    config = {
      allowUnfree = true;
    };
  };

  solarsystem = sharedOptions;

}
