{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {nixpkgs, ...}: let
    lib = nixpkgs.lib;
    hostDir = ./hosts;
    entries = builtins.readDir hostDir;

    # Nur reguläre .nix-Dateien außer common.nix
    hostFiles =
      lib.filterAttrs (
        name: type:
          type
          == "regular"
          && lib.hasSuffix ".nix" name
      )
      entries;

    mkHost = hostName: fileName:
      lib.nixosSystem {
        modules = [
          (hostDir + "/${fileName}")
          {
            networking.hostName = hostName;
            services.openssh.enable = true;
            services.tailscale.enable = true;
          }
        ];
      };
  in {
    nixosConfigurations =
      lib.mapAttrs' (
        fileName: _: let
          hostName = lib.removeSuffix ".nix" fileName;
        in
          lib.nameValuePair hostName (mkHost hostName fileName)
      )
      hostFiles;
  };
}
