{ ... }: {
  imports = [
    ./options.nix
    ./core
    ./users
    ./gpu
    ./desktop
    ./apps
    ./services
    ./nixos
    ./vm.nix
  ];
}
