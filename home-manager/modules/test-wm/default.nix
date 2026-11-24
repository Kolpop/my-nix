{
  pkgs,
  ...
}: {
  imports = [
    ./hyprland.nix
    ./kitty.nix
    ./waybar.nix
    ./rofi.nix
    ./dunst.nix
    ./hyprlock.nix
    ./hyprpaper.nix
    ./wlogout.nix
  ];

  # Тема test-wm ручная (ч/б по обоям), Catppuccin больше не нужен
  catppuccin.enable = false;

  home.pointerCursor = {
    gtk.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
  };

  gtk = {
    enable = true;

    theme = {
      package = pkgs.flat-remix-gtk;
      name = "Flat-Remix-GTK-Grey-Darkest";
    };

    iconTheme = {
      package = pkgs.papirus-icon-theme;
      name = "Papirus-Dark";
    };

    font = {
      name = "Sans";
      size = 11;
    };
  };
}
