{
  config,
  pkgs,
  ...
}: {
  services.hyprpaper = {
    enable = true;
    settings = {
      preload = [ "${./assets/wallpaper.jpg}" ];
      wallpaper = [
        {
          monitor = "eDP-1";
          path = "${./assets/wallpaper.jpg}";
        }
      ];
      splash = false;
    };
  };
}
