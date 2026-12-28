{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    colmena.url = "github:zhaofengli/colmena";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    colmena,
    disko,
    ...
  }: let
    lib = nixpkgs.lib;
    system = "x86_64-linux";
    hostDir = ./hosts;
    entries = builtins.readDir hostDir;

    # Alle Host-Ordner außer ISO-/Stick-Targets für reguläre Systeme & Colmena
    isoHosts = ["bootable-stick" "minimal"];
    hostDirs =
      lib.filterAttrs (
        name: type: type == "directory" && !(builtins.elem name isoHosts)
      )
      entries;

    commonModules = hostName: [
      (hostDir + "/${hostName}")
      disko.nixosModules.disko
      {
        networking.hostName = hostName;
        services.tailscale.enable = true;
        networking.firewall.trustedInterfaces = ["tailscale0"];
        nix.settings.experimental-features = ["nix-command" "flakes"];
        security.sudo.wheelNeedsPassword = false;
        users.users.admin = {
          isNormalUser = true;
          extraGroups = ["wheel"];
        };
      }
    ];

    mkHost = hostName:
      lib.nixosSystem {
        inherit system;
        modules = commonModules hostName;
      };

    mkHive =
      colmena.lib.makeHive {
        meta = {
          nixpkgs = import nixpkgs {inherit system;};
        };
        defaults = {
          imports = [disko.nixosModules.disko];
          services.tailscale.enable = true;
          networking.firewall.trustedInterfaces = ["tailscale0"];
          nix.settings.experimental-features = ["nix-command" "flakes"];
          security.sudo.wheelNeedsPassword = false;
          users.users.admin = {
            isNormalUser = true;
            extraGroups = ["wheel"];
          };
        };
      }
      // (
        lib.mapAttrs (
          hostName: _: {
            imports = [(hostDir + "/${hostName}")];
            networking.hostName = hostName;
            deployment = {
              targetHost = hostName;
              targetUser = "admin";
              buildOnTarget = false;
              allowLocalDeployment = true;
            };
          }
        )
        hostDirs
      );
  in {
    nixosConfigurations =
      lib.mapAttrs (hostName: _: mkHost hostName) hostDirs
      // {
        minimal = lib.nixosSystem {
          inherit system;
          modules = [
            "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
            ./hosts/minimal
          ];
        };
      };

    colmenaHive = mkHive;
  };
}
