{
  config,
  pkgs,
  ...
}: let
  palette = import ./palette.nix;
in {
  services.dunst = {
    enable = true;
    settings = {
      global = {
        frame_color = "#${palette.borderDim}";
        separator_color = "frame";
        font = "JetBrains Mono Regular 11";
        corner_radius = 10;

        offset = "(5, 5)";

        origin = "top-right";
        notification_limit = 8;
        gap_size = 7;
        frame_width = 2;
        width = 300;

        height = "(0, 100)";

        follow = "keyboard";
      };

      urgency_low = {
        background = "#${palette.surface}";
        foreground = "#${palette.fg}";
      };

      urgency_normal = {
        background = "#${palette.surface}";
        foreground = "#${palette.fg}";
      };

      urgency_critical = {
        background = "#${palette.surface}";
        foreground = "#${palette.fg}";
        frame_color = "#${palette.accent}";
      };
    };
  };
}
