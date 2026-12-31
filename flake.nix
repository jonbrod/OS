{
  description = "OS - modulare NixOS-Konfiguration (core, desktop, smartGrow, medienServer)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    colmena.url = "github:zhaofengli/colmena";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    Hyprspace.url = "github:KZDKM/Hyprspace";
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hermes-agent.url = "github:NousResearch/hermes-agent";
  };

  outputs = { self, nixpkgs, colmena, disko, home-manager, agenix, ... } @ inputs:
    let
      lib = nixpkgs.lib;
      system = "x86_64-linux";
      hostDir = ./hosts;
      entries = builtins.readDir hostDir;
      isoHosts = [ "minimal" ];
      hostDirs = lib.filterAttrs
        (name: type: type == "directory" && !(builtins.elem name isoHosts))
        entries;

      profiles = {
        laptop = "nvidia-prime";
        pc = "intel";
        server = "none";
        homeserver = "nvidia";
      };

      specialArgsFor = hostName: {
        inherit inputs self;
        host = hostName;
        username = "jonbrod";
        profile = profiles.${hostName} or "none";
      };

      baseModules = [
        ./modules
        ./roles
        home-manager.nixosModules.home-manager
        agenix.nixosModules.default
      ];

      mkHost = hostName: lib.nixosSystem {
        inherit system;
        specialArgs = specialArgsFor hostName;
        modules = baseModules ++ [
          { networking.hostName = lib.mkDefault hostName; }
          (hostDir + "/${hostName}")
        ];
      };

      minimalModules = [
        "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
      ] ++ baseModules ++ [
        { networking.hostName = lib.mkDefault "minimal"; }
        (hostDir + "/minimal")
      ];

      nixosConfigurations =
        lib.mapAttrs (hostName: _: mkHost hostName) hostDirs
        // {
          minimal = lib.nixosSystem {
            inherit system;
            specialArgs = specialArgsFor "minimal";
            modules = minimalModules;
          };
        };

      # Colmena-Ziele; targetHost kann hier für die eigene Umgebung angepasst werden.
      colmenaTargets = {
        laptop = "laptop";
        pc = "pc";
        server = "server";
        homeserver = "homeserver";
        minimal = "minimal";
      };

      colmenaArgs = hostName: {
        _module.args = {
          inherit inputs self;
          host = hostName;
          username = "jonbrod";
          profile = profiles.${hostName} or "none";
        };
      };

      hiveNodes = lib.mapAttrs (hostName: _: {
        imports = baseModules ++ [
          (colmenaArgs hostName)
          { networking.hostName = lib.mkDefault hostName; }
          (hostDir + "/${hostName}")
        ];
        deployment = {
          targetHost = colmenaTargets.${hostName} or hostName;
          targetUser = "admin";
          buildOnTarget = false;
          allowLocalDeployment = true;
        };
      }) hostDirs // {
        minimal = {
          imports = minimalModules ++ [ (colmenaArgs "minimal") ];
          deployment = {
            targetHost = colmenaTargets.minimal;
            targetUser = "admin";
            buildOnTarget = false;
            allowLocalDeployment = true;
          };
        };
      };
    in {
      inherit nixosConfigurations;

      packages.${system} = {
        minimal-iso = self.nixosConfigurations.minimal.config.system.build.isoImage;
      };

      colmenaHive = colmena.lib.makeHive ({
        meta = { nixpkgs = import nixpkgs { inherit system; }; };
        defaults = { ... }: { imports = [ disko.nixosModules.disko ]; };
      } // hiveNodes);
    };
}
