{...}: {
  imports = [
    ./hardware-configuration.nix
    ./boot.nix
    ./tailscale.nix
    ./disko.nix
  ];
}
