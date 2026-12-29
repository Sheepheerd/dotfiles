{ self, inputs, ... }:
{
  flake =
    _:
    let
      inherit (self) outputs;
      inherit (outputs) lib;

      # Hosts built from a nixpkgs other than inputs.nixpkgs. novastar uses the
      # one Aurora pins, so its kernel, Mesa and other overlaid packages come
      # from Aurora's cache instead of being compiled.
      hostNixpkgs = {
        novastar = inputs.aurora.inputs.nixpkgs;
      };

      mkNixosHost =
        { minimal }:
        configName:
        let
          nixpkgs = hostNixpkgs.${configName} or inputs.nixpkgs;
          hostLib = lib.solarsystem.mkLib nixpkgs;
        in
        hostLib.nixosSystem {
          specialArgs = {
            inherit
              inputs
              outputs
              self
              minimal
              configName
              nixpkgs
              ;
            lib = hostLib;
          };
          modules = [
            inputs.agenix.nixosModules.default
            inputs.home-manager.nixosModules.home-manager
            "${self}/hosts/nixos/${configName}"
            "${self}/modules/nixos"
          ];

        };

      mkDarwinHost =
        { minimal }:
        configName:
        inputs.nix-darwin.lib.darwinSystem {
          specialArgs = {
            inherit
              inputs
              outputs
              lib
              self
              minimal
              configName
              ;
          };
          modules = [
            inputs.home-manager.darwinModules.home-manager
            "${self}/hosts/darwin/${configName}"
            "${self}/modules/darwin"
          ];
        };

      mkHalfHost =
        { }:
        configName: type: pkgs: {
          ${configName} =
            let
              systemFunc = inputs.home-manager.lib.homeManagerConfiguration;
            in
            systemFunc {
              inherit pkgs;
              extraSpecialArgs = {
                inherit
                  inputs
                  outputs
                  self
                  configName
                  ;
                lib = self.lib;
              };
              modules = [
                "${self}/hosts/${type}/${configName}"
              ];
            };
        };

      mkHalfHostConfigs =
        {
          hosts,
          type,
          pkgs,
        }:
        lib.foldl (acc: set: acc // set) { } (lib.map (name: mkHalfHost ({ }) name type pkgs) hosts);

      nixosHosts = builtins.attrNames (
        lib.filterAttrs (_: type: type == "directory") (builtins.readDir "${self}/hosts/nixos")
      );
      darwinHosts = builtins.attrNames (
        lib.filterAttrs (_: type: type == "directory") (builtins.readDir "${self}/hosts/darwin")
      );
    in
    {
      nixosConfigurations = lib.genAttrs nixosHosts (mkNixosHost {
        minimal = false;
      });
      nixosConfigurationsMinimal = lib.genAttrs nixosHosts (mkNixosHost {
        minimal = true;
      });
      darwinConfigurations = lib.genAttrs darwinHosts (mkDarwinHost {
        minimal = false;
      });
      # darwinConfigurationsMinimal = lib.genAttrs darwinHosts (mkDarwinHost {
      #   minimal = true;
      # });

      # TODO: Build these for all architectures
      homeConfigurations = mkHalfHostConfigs {
        hosts = lib.solarsystem.readHosts "home";
        type = "home";
        pkgs = lib.solarsystem.pkgsFor.aarch64-linux;
        # pkgs = lib.solarsystem.pkgsFor.x86_64-linux;
      };

      # nodes = config.nixosConfigurations // config.darwinConfigurations;

      # Dry-build matrix for CI (.github/workflows/nix-check.yml) — derived
      # from the same host lists above so adding/removing a host directory
      # doesn't require touching CI config.
      ciMatrix = {
        include =
          (lib.map (h: {
            attr = "nixosConfigurations.${h}.config.system.build.toplevel";
            name = "nixos-${h}";
          }) nixosHosts)
          ++ (lib.map (h: {
            attr = "nixosConfigurationsMinimal.${h}.config.system.build.toplevel";
            name = "nixos-${h}-minimal";
          }) nixosHosts)
          ++ (lib.map (h: {
            attr = "darwinConfigurations.${h}.system";
            name = "darwin-${h}";
          }) darwinHosts);
      };
    };
}
