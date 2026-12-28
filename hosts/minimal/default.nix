{pkgs, ...}: {
  imports = [./tailscale.nix];

  isoImage.isoName = "nixos-minimal.iso";
  nix.settings.experimental-features = ["nix-command" "flakes"];

  # 1. Echtes OpenSSH statt nur Tailscale SSH (verhindert den ssh-copy-id-Hänger)
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = false;
    };
  };

  # 2. Passwortloses sudo für nixos-anywhere & colmena
  security.sudo.wheelNeedsPassword = false;

  # 3. User + Key für direkten Login und nixos-anywhere
  users.users.admin = {
    isNormalUser = true;
    extraGroups = ["wheel"];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJVXttq9k1niasz022F62ipMWAcw/IW8DTllR6xQdvn2 jonbrod@laptop"
    ];
  };

  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJVXttq9k1niasz022F62ipMWAcw/IW8DTllR6xQdvn2 jonbrod@laptop"
  ];

  # 4. Nützliche Tools im Live-System
  environment.systemPackages = with pkgs; [
    yazi
    btop
    git
    parted
    gptfdisk
  ];
}
