{ config, lib, ... }:
let cfg = config.os.services.victoriametrics;
in {
  options.os.services.victoriametrics = {
    enable = lib.mkEnableOption "VictoriaMetrics";
    listenAddress = lib.mkOption { type = lib.types.str; default = "127.0.0.1:8428"; };
    retentionPeriod = lib.mkOption { type = lib.types.str; default = "5y"; };
  };
  config = lib.mkIf cfg.enable {
    services.victoriametrics = {
      enable = true;
      listenAddress = cfg.listenAddress;
      retentionPeriod = cfg.retentionPeriod;
    };
  };
}
