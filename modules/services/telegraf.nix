{ config, lib, pkgs, ... }:

let
  cfg = config.os.services.telegraf;

  # Nextcloud-Hostname wird automatisch aus der Nextcloud-Config übernommen
  ncHost = cfg.nextcloudHost;

  # IP deines Routers (Fritzbox-Standard ist 192.168.178.1)
  routerIp = cfg.routerIp;

  # Kleines Skript: Tailscale-Status als JSON für Telegraf
  tailscaleStatus = pkgs.writeShellScript "telegraf-tailscale-status" ''
    ${config.services.tailscale.package}/bin/tailscale status --json \
      | ${pkgs.jq}/bin/jq -c '{
          online: (if .Self.Online then 1 else 0 end),
          peers_total: ((.Peer // {}) | length),
          peers_online: ([(.Peer // {})[] | select(.Online)] | length)
        }'
  '';

  # Starlark-Skript: Taupunkt und VPD aus Temperatur + Luftfeuchte
  # (eigene Datei, damit in der Telegraf-Config nur der Pfad steht)
  taupunktVpd = pkgs.writeText "taupunkt-vpd.star" ''
    load("math.star", "math")

    def apply(metric):
        t = metric.fields.get("temperature")
        rh = metric.fields.get("humidity")
        if t == None or rh == None or rh <= 0:
            return metric
        # Saettigungsdampfdruck in kPa
        svp = 0.6108 * math.exp(17.27 * t / (t + 237.3))
        # VPD (Dampfdruckdefizit) in kPa
        metric.fields["vpd"] = svp * (1 - rh / 100.0)
        # Taupunkt in Grad Celsius
        g = (17.27 * t) / (237.7 + t) + math.log(rh / 100.0)
        metric.fields["dewpoint"] = (237.7 * g) / (17.27 - g)
        return metric
  '';

  # Dienste, deren CPU-/RAM-Verbrauch einzeln erfasst wird
  ueberwachteDienste = [
    "zigbee2mqtt"
    "mosquitto"
    "victoriametrics"
    "grafana"
    "telegraf"
    "nginx"
    "postgresql"
    "phpfpm-nextcloud"
    "podman-homeassistant"
  ];
in {
  options.os.services.telegraf = {
    enable = lib.mkEnableOption "Telegraf Monitoring";
    routerIp = lib.mkOption { type = lib.types.str; default = "192.168.42.1"; };
    nextcloudHost = lib.mkOption { type = lib.types.str; default = config.os.tsHost; };
    environmentFiles = lib.mkOption { type = lib.types.listOf lib.types.str; default = [ "/var/lib/secrets/telegraf.env" ]; };
  };

  config = lib.mkIf cfg.enable {
  services.telegraf = {
    enable = true;

    # Enthält NC_TOKEN=... (und später ggf. weitere Passwörter)
    environmentFiles = cfg.environmentFiles;

    extraConfig = {
      agent = {
        interval = "15s";
        flush_interval = "10s";
        skip_processors_after_aggregators = true;
      };

      # =============================================================
      # INPUTS
      # =============================================================
      inputs = {

        # --- Zigbee-Sensoren über MQTT --------------------------------
        mqtt_consumer = [
          {
            servers = [ "tcp://127.0.0.1:1883" ];
            topics = [ "zigbee2mqtt/+" ];
            client_id = "telegraf";
            qos = 1;
            persistent_session = false;

            data_format = "json";
            json_string_fields = [ "state" ];   # z. B. ON/OFF von Steckdosen (wird unten in 1/0 umgewandelt)
            name_override = "zigbee";
            tagexclude = [ "topic" ];
            fieldexclude = [ "update_*" "comfort_*" "*_calibration" ];

            topic_parsing = [
              {
                topic = "zigbee2mqtt/+";
                tags = "_/device";
              }
            ];
          }
        ];

        # --- System -----------------------------------------------------
        cpu = [
          {
            percpu = false;
            totalcpu = true;
            collect_cpu_time = false;
            report_active = true;
          }
        ];
        mem = [ { } ];
        swap = [ { } ];
        system = [ { } ];
        kernel = [ { } ];
        processes = [ { } ];
        temp = [ { } ];
        disk = [ { mount_points = [ "/" "/boot" ]; } ];
        diskio = [ { } ];
        net = [ { } ];

        # --- Festplatten-Gesundheit (S.M.A.R.T.) -------------------------
        smartctl = [
          {
            path = "${pkgs.smartmontools}/bin/smartctl";
            use_sudo = true;
            interval = "1h";
          }
        ];

        # --- Zustand der Dienste ----------------------------------------
        systemd_units = [
          {
            pattern = "mosquitto.service zigbee2mqtt.service victoriametrics.service grafana.service telegraf.service podman-homeassistant.service nginx.service postgresql.service phpfpm-nextcloud.service tailscaled.service";
          }
        ];

        # --- CPU/RAM pro Dienst -----------------------------------------
        procstat = map (dienst: {
          systemd_unit = "${dienst}.service";
          include_systemd_children = true;
          fielddrop = [ "cmdline" ];
        }) ueberwachteDienste;

        # --- Erreichbarkeit -----------------------------------------------
        ping = [
          {
            urls = [ "1.1.1.1" "8.8.8.8" routerIp ];
            method = "native";
            count = 3;
            interval = "1m";
          }
        ];

        http_response = [
          {
            urls = [ "http://127.0.0.1/status.php" ];
            headers = { Host = ncHost; };
            response_status_code = 200;
            interval = "1m";
            tags = { dienst = "nextcloud"; };
          }
          {
            urls = [ "http://127.0.0.1:3000/api/health" ];
            response_status_code = 200;
            interval = "1m";
            tags = { dienst = "grafana"; };
          }
          {
            # nur sinnvoll, wenn Home Assistant auf Port 8123 am Server erreichbar ist
            urls = [ "http://127.0.0.1:8123" ];
            interval = "1m";
            tags = { dienst = "homeassistant"; };
          }
        ];

        net_response = [
          {
            protocol = "tcp";
            address = "127.0.0.1:1883";
            interval = "1m";
            tags = { dienst = "mosquitto"; };
          }
          {
            protocol = "tcp";
            address = "127.0.0.1:8428";
            interval = "1m";
            tags = { dienst = "victoriametrics"; };
          }
        ];

        # --- Internet-Geschwindigkeit -----------------------------------
        # Achtung: jeder Test verbraucht Datenvolumen
        internet_speed = [ { interval = "1h"; } ];

        # --- Nextcloud: Datenbank & Serverinfo --------------------------
        postgresql = [
          {
            address = "host=/run/postgresql user=telegraf dbname=postgres sslmode=disable";
            interval = "1m";
            # nicht den ganzen Start abbrechen, falls die Datenbank noch nicht bereit ist
            startup_error_behavior = "retry";
          }
        ];

        http = [
          {
            urls = [ "http://127.0.0.1/ocs/v2.php/apps/serverinfo/api/v1/info?format=json" ];
            headers = {
              Host = ncHost;
              "NC-Token" = "\${NC_TOKEN}";
            };
            data_format = "json";
            json_query = "ocs.data";
            name_override = "nextcloud";
            interval = "5m";
          }
        ];

        # --- Tailscale-Status über eigenes Skript -----------------------
        exec = [
          {
            commands = [ "${tailscaleStatus}" ];
            data_format = "json";
            name_override = "tailscale";
            interval = "1m";
            timeout = "10s";
          }
        ];

        # --- OPTIONAL: bewusst auskommentiert ----------------------------

        # Redis (Nextcloud-Cache): Telegraf müsste dafür in die Gruppe "nextcloud"
        # und könnte dann auch Nextcloud-Dateien lesen -> nicht empfohlen.
        # redis = [ { servers = [ "unix:///run/redis-nextcloud/redis.sock" ]; } ];

        # Podman-Container (Home Assistant): Zugriff auf den Podman-Socket
        # entspricht Root-Rechten -> nur aktivieren, wenn du das bewusst willst.
        # docker = [ { endpoint = "unix:///run/podman/podman.sock"; } ];

        # Fritzbox (Internet, WLAN, DSL) und Fritzbox-Smarthome:
        # Fritzbox-Benutzer anlegen, FRITZ_PASSWORD in telegraf.env eintragen.
        # fritzbox = [ { urls = [ "http://telegraf:\${FRITZ_PASSWORD}@${routerIp}:49000/" ]; interval = "1m"; } ];
        # fritzbox_smarthome = [ { urls = [ "http://telegraf:\${FRITZ_PASSWORD}@${routerIp}/" ]; interval = "1m"; } ];
      };

      # =============================================================
      # PROCESSORS – verändern Werte, bevor sie gespeichert werden
      # =============================================================
      processors = {

        # 1. Gerätenamen vereinheitlichen: "Test Sensor" -> "test_sensor"
        strings = [
          {
            order = 1;
            namepass = [ "zigbee" ];
            lowercase = [ { tag = "device"; } ];
            replace = [ { tag = "device"; old = " "; new = "_"; } ];
          }
        ];

        # 2. Text in Zahlen umwandeln: ON -> 1, OFF -> 0
        enum = [
          {
            order = 2;
            namepass = [ "zigbee" ];
            mapping = [
              {
                fields = [ "state" ];
                default = -1;
                value_mappings = { ON = 1; OFF = 0; };
              }
            ];
          }
        ];

        # 3. Zigbee-Linkqualität von 0–255 in 0–100 % umrechnen
        scale = [
          {
            order = 3;
            namepass = [ "zigbee" ];
            scaling = [
              {
                fields = [ "linkquality" ];
                # Telegraf erwartet hier Kommazahlen, daher ".0"
                input_minimum = 0.0;
                input_maximum = 255.0;
                output_minimum = 0.0;
                output_maximum = 100.0;
              }
            ];
          }
        ];

        # 4. Taupunkt und VPD aus Temperatur + Luftfeuchte berechnen
        starlark = [
          {
            order = 4;
            namepass = [ "zigbee" ];
            script = "${taupunktVpd}";
          }
          {
            namepass = [ "procstat" ];
            source = ''
              load('time.star', 'time')

              def apply(metric):
                created = metric.fields.get('created_at')
                if created != None:
                  age_ns = metric.time - created
                  if age_ns >= 0:
                    metric.fields['age_ns'] = age_ns
                return metric
            '';
          }        
        ];

        # 5. Dienst-Status nur speichern, wenn er sich ändert (max. alle 5 Min. trotzdem)
        dedup = [
          {
            order = 5;
            namepass = [ "systemd_units" ];
            dedup_interval = "5m";
          }
        ];
      };

      # =============================================================
      # AGGREGATORS – aktuell nicht nötig, nur als Beispiel
      # =============================================================
      # aggregators.basicstats = [
      #   {
      #     period = "1m";
      #     drop_original = false;
      #     stats = [ "mean" "min" "max" ];
      #     namepass = [ "zigbee" ];
      #   }
      # ];

      # =============================================================
      # OUTPUT
      # =============================================================
      outputs.influxdb = [
        {
          urls = [ "http://127.0.0.1:8428" ];
          database = "zigbee";
          skip_database_creation = true;
        }
      ];
    };
  };

  # ---------------------------------------------------------------
  # Rechte, die einzelne Inputs brauchen
  # ---------------------------------------------------------------

  # ping (native) braucht Raw-Sockets
  systemd.services.telegraf.serviceConfig.AmbientCapabilities = [ "CAP_NET_RAW" ];

  # sudo liegt unter /run/wrappers/bin (für smartctl)
  systemd.services.telegraf.path = [ "/run/wrappers" ];

  # smartctl darf ohne Passwort als root laufen – nur dieser eine Befehl
  security.sudo.extraRules = [
    {
      users = [ "telegraf" ];
      commands = [
        {
          command = "${pkgs.smartmontools}/bin/smartctl";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  # Datenbank-Benutzer für den postgresql-Input (Login über Unix-Socket, ohne Passwort)
  services.postgresql.ensureUsers = [ { name = "telegraf"; } ];

  # Telegraf erst starten, wenn der Datenbank-Benutzer angelegt ist
  systemd.services.telegraf.after = [ "postgresql-setup.service" ];
  };
}
