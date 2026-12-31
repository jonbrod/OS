{ ... }: {
  imports = [
    ./basePackages.nix
    ./git.nix
    ./keyboard.nix
    ./localization.nix
    ./network.nix
    ./nix.nix
    ./security.nix
    ./ssh.nix
    ./system.nix
    ./tailscale.nix
    ./yazi.nix
  ];
}
