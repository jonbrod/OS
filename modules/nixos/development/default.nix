{ ... }: {
  imports = [
    ./claude-code.nix
    ./direnv.nix
    ./docker.nix
    ./git.nix
    ./latex.nix
    ./lean-math.nix
    ./utils.nix
    ./vscode.nix
  ];
}
