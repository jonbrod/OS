{...}: {
  imports = [
    ./tailscale.nix
  ];

  isoImage.isoName = "nixos-bootstrap-tailscale.iso";

  nix.settings.experimental-features = ["nix-command" "flakes"];

  security.sudo.wheelNeedsPassword = false;

  users.users.admin = {
    isNormalUser = true;
    extraGroups = ["wheel"];
    initialPassword = "bootstrap-admin";
  };
}
