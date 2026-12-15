{
  self,
  ...
}:
let
  mainUser = "sheep";
  sharedOptions = {
    inherit mainUser;
    isLaptop = true;
    isNixos = false;
    isLinux = true;
  };
in
{

  imports = [
    "${self}/modules/home"
    ../../../profiles/home/reduced
    ../../../profiles/home/nixvim
    ../../../profiles/home/laptop
  ];

  nixpkgs = {
    config = {
      allowUnfree = true;
    };
  };

  home.stateVersion = "25.05";
  solarsystem = sharedOptions;

}
