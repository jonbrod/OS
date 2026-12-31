{ ... }: {
  imports = [
    ./dashboard.nix
    ./grafana.nix
    ./homeassistant.nix
    ./mosquitto.nix
    ./nextcloud.nix
    ./raid.nix
    ./syncthing.nix
    ./telegraf.nix
    ./victoriametrics.nix
    ./zigbee.nix
  ];
}
