{ ... }: {
  imports = [
    ./backup.nix
    ./pi-hole
    ./searxng
    ./minecraft
    ./openwebui
    ./hermes
    ./inference/llama-cpp
    ./inference/model-gateway
    ./inference/proxy
    ./inference/ninfer
    ./inference/strata
    ./inference/trellis2
    ./inference/dnd-toggle.nix
  ];
}
