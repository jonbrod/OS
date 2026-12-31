{
  ...
}: {
  services.hyprpaper = {
    enable = true;
    settings = {
      preload = [
        "~/Wallpaper/wandelndeSchloss.jpg"
        "~/Wallpaper/Katzen.jpg"
      ];
      wallpaper = [
        # By display
        #"DP-2,~/wallpapers/wallpaper2.jpg"
        # By default/fallback
        {
          monitor = "Virtual-1";
          path = "~/Wallpaper/wandelndeSchloss.jpg";
        }
        {
          monitor = "eDP-1";
          path = "~/Wallpaper/wandelndeSchloss.jpg";
        }
        {
          monitor = "HDMI-A-1";
          path = "~/Wallpaper/Katzen.jpg";
        }
      ];
    };
  };
}