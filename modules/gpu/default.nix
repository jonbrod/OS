{ ... }: {
  imports = [
    ./amd.nix
    ./intel.nix
    ./local-hardware-clock.nix
    ./nvidia.nix
    ./nvidia-prime.nix
    ./nvidia-amd-hybrid.nix
    ./vm-guest.nix
    ./gpu-profile.nix
  ];
}
