# hosts/common.nix
{
  system.stateVersion = "26.05"; # an deinen installierten Stand anpassen
  nix.settings.experimental-features = ["nix-command" "flakes"];
  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJVXttq9k1niasz022F62ipMWAcw/IW8DTllR6xQdvn2 jonbrod@laptop"
  ];
}
