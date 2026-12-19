{
  config,
  pkgs,
  ...
}: let
  # Маленький трекер активности: читает /dev/input и обновляет timestamp.
  # Нужен только для того, чтобы имя пользователя исчезало, когда он бездействует:
  # у hyprlock нет встроенного «скрыть label по таймауту».
  activityDaemon = pkgs.writeTextFile {
    name = "hyprlock-activity";
    executable = true;
    text = ''
      #!${pkgs.perl}/bin/perl
      use strict;
      use warnings;

      my $dir   = $ENV{XDG_RUNTIME_DIR} || "/run/user/$<";
      my $state = "$dir/hyprlock-activity";
      my $alive = "$dir/hyprlock-activity.alive";

      sub touch_file {
          my ($path) = @_;
          open(my $fh, '>>', $path) or return;
          close($fh);
          utime(undef, undef, $path);
      }

      my @children;
      $SIG{TERM} = $SIG{INT} = sub {
          kill 'TERM', @children;
          exit 0;
      };

      touch_file($state);
      touch_file($alive);

      # по одному читателю на каждое доступное input-устройство
      for my $dev (glob('/dev/input/event*')) {
          next unless -r $dev;
          my $pid = fork();
          next unless defined $pid;
          if ($pid == 0) {
              open(my $fh, '<:raw', $dev) or exit 1;
              my $buf;
              my $last = 0;
              while (1) {
                  my $n = sysread($fh, $buf, 24);
                  last if !defined($n) || $n == 0;
                  my $now = time();
                  if ($now != $last) {
                      touch_file($state);
                      $last = $now;
                  }
              }
              exit 0;
          }
          push @children, $pid;
      }

      # нет доступных устройств — пусть helper покажет имя (безопасный фолбэк)
      exit 0 unless @children;

      # heartbeat: по нему helper понимает, что трекер вообще жив.
      # Если любой читатель умер — выходим, чтобы имя снова стало видимым.
      my $ticks = 0;
      while (1) {
          sleep 1;
          if (++$ticks >= 10) {
              touch_file($alive);
              $ticks = 0;
          }
          my $r = waitpid(-1, 1);
          if ($r != 0) {
              kill 'TERM', @children;
              exit 0;
          }
      }
    '';
  };

  # Что показывать в label с именем: имя только если была активность <= 2 c назад.
  # Если трекер не запущен/умер — имя показывается всегда (безопасный фолбэк).
  userLabel = pkgs.writeShellApplication {
    name = "hyprlock-user";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      dir="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
      alive="$dir/hyprlock-activity.alive"
      state="$dir/hyprlock-activity"
      user="''${USER:-$(id -un)}"

      now=$(date +%s)

      if [ ! -e "$alive" ]; then
        printf '%s' "$user"
        exit 0
      fi

      alive_age=$(( now - $(stat -c %Y "$alive" 2>/dev/null || echo 0) ))
      if [ "$alive_age" -gt 30 ]; then
        printf '%s' "$user"
        exit 0
      fi

      state_age=$(( now - $(stat -c %Y "$state" 2>/dev/null || echo 0) ))
      if [ "$state_age" -le 2 ]; then
        printf '%s' "$user"
      fi
    '';
  };

  # Обёртка запускает трекер только на время блокировки и гасит его после
  # разблокировки: не читаем /dev/input постоянно, только когда экран заперт.
  lockWrapper = pkgs.writeShellApplication {
    name = "hyprlock";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      dir="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

      ${activityDaemon} &
      tracker=$!

      cleanup() {
        kill "$tracker" 2>/dev/null || true
        wait "$tracker" 2>/dev/null || true
        rm -f "$dir/hyprlock-activity" "$dir/hyprlock-activity.alive"
      }
      trap cleanup EXIT

      ${pkgs.hyprlock}/bin/hyprlock "$@"
    '';
  };
in {
  programs.hyprlock = {
    enable = true;

    # В PATH попадает обёртка с тем же именем, поэтому `hyprlock` в биндах
    # продолжает работать как раньше.
    package = lockWrapper;

    settings = {
      general = {
        hide_cursor = true;
      };

      background = [
        {
          monitor = "";
          # Симлинк обновляется меню обоев, поэтому локскрин всегда в тон
          path = "${config.xdg.cacheHome}/wallpaper/current";
          # Картинку не блюрим — она и есть главный элемент, только чуть приглушаем
          blur_passes = 0;
          noise = 0.0;
          contrast = 1.0;
          brightness = 0.85;
          vibrancy = 0.0;
        }
      ];

      label = [
        # Имя пользователя — видно только при активности
        {
          monitor = "";
          text = "cmd[update:500] ${userLabel}/bin/hyprlock-user";
          color = "rgba(158, 158, 158, 1.0)";
          font_size = 12;
          font_family = "JetBrains Mono";
          position = "-400, -150";
          halign = "center";
          valign = "center";
        }

        # Дата — мелкая строка над часами
        {
          monitor = "";
          text = ''cmd[update:60000] date +"%A, %d %B"'';
          color = "rgba(158, 158, 158, 1.0)";
          font_size = 13;
          font_family = "JetBrains Mono";
          position = "-400, -105";
          halign = "center";
          valign = "center";
        }

        # Часы — единственный крупный элемент
        {
          monitor = "";
          text = "$TIME";
          color = "rgba(235, 235, 235, 1.0)";
          font_size = 96;
          font_family = "JetBrains Mono Light";
          position = "-400, -30";
          halign = "center";
          valign = "center";
        }
      ];

      # Тонкая линия под часами
      shape = [
        {
          monitor = "";
          size = "120, 1";
          color = "rgba(235, 235, 235, 0.18)";
          position = "-400, 55";
          halign = "center";
          valign = "center";
        }
      ];

      # Поле пароля: исчезает через 1.5 с без ввода, возвращается на первую клавишу
      "input-field" = [
        {
          monitor = "";
          size = "280, 46";
          position = "-400, 140";
          halign = "center";
          valign = "center";

          outline_thickness = 1;
          rounding = 23;

          inner_color = "rgba(10, 10, 10, 0.35)";
          outer_color = "rgba(235, 235, 235, 0.22)";

          font_color = "rgba(235, 235, 235, 0.92)";
          font_family = "JetBrains Mono";

          dots_size = 0.22;
          dots_spacing = 0.25;
          dots_center = true;
          dots_rounding = -1;

          fade_on_empty = true;
          fade_timeout = 1500;

          placeholder_text = "password";
          fail_text = "$PAMFAIL";
          fail_color = "rgba(255, 255, 255, 0.85)";
          check_color = "rgba(255, 255, 255, 0.85)";

          hide_input = false;
        }
      ];
    };

    # Плавные появления/исчезновения (в settings нельзя два animation подряд)
    extraConfig = ''
      animations {
          enabled = true
          bezier = soft, 0.25, 0.1, 0.25, 1
          animation = fadeIn, 1, 5, soft
          animation = fadeOut, 1, 5, soft
          animation = inputFieldFade, 1, 6, soft
      }
    '';
  };
}
