{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    colmena.url = "github:zhaofengli/colmena";
  };

  outputs = {
    nixpkgs,
    colmena,
    ...
  }: let
    lib = nixpkgs.lib;
    system = "x86_64-linux";
    hostDir = ./hosts;
    entries = builtins.readDir hostDir;

    # Alle Host-Ordner außer dem Boot-Stick für reguläre Systeme / Colmena
    hostDirs =
      lib.filterAttrs (
        name: type: type == "directory" && name != "bootable-stick"
      )
      entries;

    commonModules = hostName: [
      (hostDir + "/${hostName}")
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

    mkHive = colmena.lib.makeHive (
      {
        meta = {
          nixpkgs = import nixpkgs {inherit system;};
        };
      }
      // lib.mapAttrs (
        hostName: _: {
          imports = commonModules hostName;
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
        bootable-stick = lib.nixosSystem {
          inherit system;
          modules = [
            "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
            ./hosts/bootable-stick
          ];
        };
      };

    colmenaHive = mkHive;
  };
}
