{
  pkgs,
  ...
}: let
  palette = import ./palette.nix;
in {
  programs.kitty = {
    enable = true;
    settings = {
      font_family = "JetBrainsMono Nerd Font";
      font_size = 12.0;
      window_padding_width = 25;
      confirm_os_window_close = 0;

      # Ч/б палитра по обоям
      background = "#${palette.bg}";
      foreground = "#${palette.fg}";
      cursor = "#${palette.accent}";
      cursor_text_color = "#${palette.bg}";
      selection_background = "#${palette.borderDim}";
      selection_foreground = "#${palette.accent}";
      url_color = "#${palette.dim}";

      active_border_color = "#${palette.borderDim}";
      inactive_border_color = "#${palette.surface2}";

      color0 = "#${palette.bg}";
      color8 = "#${palette.borderDim}";
      color1 = "#${palette.muted}";
      color9 = "#${palette.muted}";
      color2 = "#${palette.dim}";
      color10 = "#${palette.dim}";
      color3 = "#c0c0c0";
      color11 = "#c0c0c0";
      color4 = "#${palette.dim}";
      color12 = "#${palette.dim}";
      color5 = "#${palette.fg}";
      color13 = "#${palette.fg}";
      color6 = "#${palette.fg}";
      color14 = "#${palette.accent}";
      color7 = "#${palette.fg}";
      color15 = "#${palette.accent}";
    };
  };

  home.packages = [
    pkgs.nerd-fonts.jetbrains-mono
  ];
}
