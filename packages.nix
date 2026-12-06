{ pkgs, inputs, ... }: 

# chmod -R u+rwX /home/boris/.local/share/vscode-doki/vscode для doki theme 
let
  vscode-doki = pkgs.writeShellScriptBin "code" ''
    set -e

    export XDG_DATA_DIRS="${pkgs.gtk3}/share/gsettings-schemas/gtk+3-${pkgs.gtk3.version}:''${XDG_DATA_DIRS:-}"

    SRC="${pkgs.vscode}/lib/vscode"
    DATA="''${XDG_DATA_HOME:-$HOME/.local/share}/vscode-doki"
    DST="$DATA/vscode"

    mkdir -p "$DATA"

    if [ ! -e "$DST/code" ]; then
      echo "Создаю writable VS Code для Doki..."
      cp -a "$SRC" "$DST"
    fi
    
    EXT="$DATA/extensions"
    mkdir -p "$EXT"

    export VSCODE_EXTENSIONS="$EXT"
    exec "$DST/code" "$@"
  '';

in {
  programs.gdk-pixbuf.modulePackages = [ pkgs.librsvg ];

  services.flatpak.enable = true;

  i18n.inputMethod = {
    enabled = "fcitx5";
    fcitx5.addons = with pkgs; [
      fcitx5-mozc
      fcitx5-gtk
    ];
  };

  environment.systemPackages = with pkgs; [
    # игры
    inputs.prismalauncher.packages.${pkgs.system}.prismlauncher
    temurin-bin-25

    # Основная хуйня
    ocl-icd
    vim
    wget
    curl
    wl-clipboard
    wireplumber
    brightnessctl
    nwg-look
    libnotify
    dunst
    wlogout
    flatpak
    adwaita-icon-theme
    julia
    unzip
    zip
    cliphist
    clipse
    steam-run
    pavucontrol
    qbittorrent
    wine

    # Утилиты для аудита Wi-Fi и работы с Hashcat
    hashcat
    aircrack-ng
    hcxtools
    hcxdumptool
    iw

    # CLI чтобы повыебываться
    hollywood
    genact
    cmatrix
    cbonsai
    btop
    cava

    # Hyprland
    waybar
    rofi
    hyprlock
    hypridle
    hyprpaper

    # Програмки
    telegram-desktop
    firefox
    thunar
    kitty
    flameshot
    figma-linux
    discord-ptb
    gnome-pomodoro
    libreoffice-qt
    inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default
    lazydocker

    # Разработка
    gnumake
    gcc
    clang
    cmake
    unzip
    zip
    wget
    curl
    python3
    python3Packages.pip
    python3Packages.virtualenv
    nodejs_22
    corepack
    temurin-bin-21
    maven
    gradle
    vscode-doki
    stockfish
    libgdiplus
    bubblewrap
    socat
    ripgrep
    bash
  ];

  virtualisation.docker = {
    enable = true;
  };

  programs.nix-ld = {
  enable = true;

  libraries = with pkgs; [
    # Mozilla / NSS
    nspr
    nss

    # GTK
    gtk3
    glib
    atk
    at-spi2-atk
    at-spi2-core
    cairo
    pango
    gdk-pixbuf
    harfbuzz
    freetype
    fontconfig

    # X11
    libX11
    libxcb
    libXcomposite
    libXdamage
    libXext
    libXfixes
    libXrandr
    libXrender
    libXtst
    libXi
    libXcursor
    libXinerama
    libXau
    libXdmcp

    # Graphics
    libGL
    mesa
    libgbm
    libdrm
    libxkbcommon

    # Audio
    alsa-lib
    pipewire

    # System
    stdenv.cc.cc
    zlib
    expat
    dbus
    systemd
    cups

    # Other dependencies
    curl
    openssl
    libuuid
    libnotify
  ];
};
      
  fonts = {
    enableDefaultPackages = true;

    packages = with pkgs; [
      jetbrains-mono
      noto-fonts
      noto-fonts-cjk-sans # Для аниме девочек
      noto-fonts-color-emoji # Для смайликов
      font-awesome # иконки

      nerd-fonts.jetbrains-mono
      nerd-fonts.fira-code
      nerd-fonts.symbols-only # Хуйня
    ];

    fontconfig = {
      enable = true;
      defaultFonts = {
        monospace = [ "JetBrainsMono Nerd Font" ];
        sansSerif = [ "Noto Sans" ];
        serif = [ "Noto Serif" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };
}
