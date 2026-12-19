{
  config,
  lib,
  pkgs,
  ...
}: let
  # Обои, которые попадают в ~/.local/share/wallpapers.
  # В эту же папку можно докидывать свои файлы — меню их увидит.
  wallpapers = [
    {
      file = "monochrome.jpg";
      source = ./assets/wallpapers/monochrome.jpg;
    }
    {
      file = "nixos.jpg";
      source = ./assets/wallpapers/nixos.jpg;
    }
    {
      file = "k-on-christmas.jpg";
      source = ./assets/wallpapers/k-on-christmas.jpg;
    }
    {
      file = "yui-christmas.jpg";
      source = ./assets/wallpapers/yui-christmas.jpg;
    }
  ];

  wallpaperDir = "${config.xdg.dataHome}/wallpapers";
  defaultWallpaper = "${wallpaperDir}/monochrome.jpg";

  # Симлинк на текущие обои: по нему hyprlock берёт фон,
  # поэтому локскрин всегда совпадает с выбранными обоями.
  currentLink = "${config.xdg.cacheHome}/wallpaper/current";

  # Меню выбора обоев: rofi с превью, переключение через awww с анимацией.
  wallpaperMenu = pkgs.writeShellApplication {
    name = "wallpaper-menu";
    runtimeInputs = [
      pkgs.awww
      pkgs.rofi
      pkgs.coreutils
    ];
    text = ''
      dir="''${XDG_DATA_HOME:-$HOME/.local/share}/wallpapers"
      link="${currentLink}"

      if [ ! -d "$dir" ]; then
        echo "Wallpaper directory not found: $dir" >&2
        exit 1
      fi

      choice=$(
        for f in "$dir"/*; do
          [ -f "$f" ] || continue
          case "''${f,,}" in
            *.jpg|*.jpeg|*.png|*.webp) ;;
            *) continue ;;
          esac
          base=$(basename "$f")
          printf '%s\0icon\x1f%s\n' "''${base%.*}" "$f"
        done |
          rofi -dmenu -i -show-icons -no-sidebar-mode -p "Wallpaper" \
            -theme-str 'window { width: 560px; height: 800px; }' \
            -theme-str 'listview { columns: 1; lines: 4; }' \
            -theme-str 'element { padding: 10px; }' \
            -theme-str 'element-icon { size: 150px; }'
      ) || exit 0

      [ -n "$choice" ] || exit 0

      path=""
      for f in "$dir"/*; do
        [ -f "$f" ] || continue
        base=$(basename "$f")
        if [ "''${base%.*}" = "$choice" ]; then
          path="$f"
          break
        fi
      done
      [ -n "$path" ] || exit 1

      mkdir -p "$(dirname "$link")"
      ln -sfn "$path" "$link"

      if ! awww query >/dev/null 2>&1; then
        awww-daemon >/dev/null 2>&1 &
        for _ in $(seq 1 50); do
          awww query >/dev/null 2>&1 && break
          sleep 0.1
        done
      fi

      awww img "$path" \
        --resize crop \
        --transition-type grow \
        --transition-pos center \
        --transition-duration 1.2 \
        --transition-fps 60 \
        --transition-bezier 0.22,1,0.36,1
    '';
  };

  # Запуск при старте Hyprland: поднять демон и вернуть последние обои.
  wallpaperInit = pkgs.writeShellApplication {
    name = "wallpaper-init";
    runtimeInputs = [
      pkgs.awww
      pkgs.coreutils
    ];
    text = ''
      link="${currentLink}"
      default="${defaultWallpaper}"

      img=$(readlink -f "$link" 2>/dev/null || true)
      [ -f "$img" ] || img="$default"

      mkdir -p "$(dirname "$link")"
      ln -sfn "$img" "$link"

      if ! awww query >/dev/null 2>&1; then
        awww-daemon >/dev/null 2>&1 &
        for _ in $(seq 1 50); do
          awww query >/dev/null 2>&1 && break
          sleep 0.1
        done
      fi

      awww img "$img" \
        --resize crop \
        --transition-type fade \
        --transition-duration 1.0 \
        --transition-fps 60 \
        --transition-bezier 0.22,1,0.36,1 || true
    '';
  };
in {
  home.packages = [
    pkgs.awww
    wallpaperMenu
    wallpaperInit
  ];

  home.file = lib.listToAttrs (map (w: {
    name = lib.removePrefix "${config.home.homeDirectory}/" "${wallpaperDir}/${w.file}";
    value.source = w.source;
  }) wallpapers);

  # Сразу после активации создаём симлинк, чтобы hyprlock не остался без фона
  # до первого запуска wallpaper-init.
  home.activation.wallpaperLink = lib.hm.dag.entryAfter ["writeBoundary"] ''
    link="${currentLink}"
    if [ ! -e "$link" ]; then
      run mkdir -p "$(dirname "$link")"
      run ln -sfn "${defaultWallpaper}" "$link"
    fi
  '';
}
