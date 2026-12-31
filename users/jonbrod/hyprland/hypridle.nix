{...}: {
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "noctalia-shell ipc call lockScreen lock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "hyprctl dispatch dpms on";
      };

      listener = [
        {
          timeout = 530; # 9,5 Minuten: Helligkeit sichern und auf 10 % dimmen
          on-timeout = "brightnessctl -s -e set 10%";
          on-resume = "brightnessctl -r";
        }
        {
          timeout = 600; # 10 Minuten: Sperren über Noctalia
          on-timeout = "loginctl lock-session";
        }
        {
          timeout = 630; # 10,5 Minuten: Monitor ausschalten
          on-timeout = "hyprctl dispatch dpms off";
          on-resume = "hyprctl dispatch dpms on";
        }
      ];
    };
  };
}
