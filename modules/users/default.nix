{ config, lib, inputs, pkgs, host, profile, self, ... }:
let
  enabledUsers =
    lib.optional config.os.users.admin.enable config.os.users.admin.username
    ++ lib.optional config.os.users.jonbrod.enable "jonbrod"
    ++ lib.optional config.os.users.ccc37.enable "ccc37"
    ++ lib.optional config.os.users.ndrfragt.enable "NDRfragt";
in {
  imports = [
    ./admin.nix
    ./ccc37.nix
    ./jonbrod.nix
    ./ndrfragt.nix
  ];

  config = {
    home-manager = {
      useUserPackages = lib.mkDefault true;
      useGlobalPkgs = lib.mkDefault true;
      sharedModules = [ inputs.nixvim.homeModules.nixvim ];
      backupFileExtension = lib.mkDefault "backup";
      extraSpecialArgs = { inherit inputs host profile pkgs self; };
    };
    nix.settings.allowed-users = lib.mkDefault ([ "root" ] ++ enabledUsers);
    nix.settings.trusted-users = lib.mkDefault ([ "root" ] ++ enabledUsers);
  };
}
