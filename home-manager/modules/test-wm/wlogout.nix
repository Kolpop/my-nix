{
  config,
  pkgs,
  ...
}: let
  palette = import ./palette.nix;
  icons = "${pkgs.wlogout}/share/wlogout/icons";
in {
  programs.wlogout = {
    enable = true;

    # Свой ч/б стиль: Catppuccin отключён, иконки берём из пакета wlogout
    style = ''
      * {
        background-image: none;
        box-shadow: none;
        font-family: JetBrainsMono Nerd Font;
      }

      window {
        background-color: rgba(2, 2, 2, 0.92);
      }

      button {
        border-radius: 8px;
        border: 1px solid #${palette.borderDim};
        color: #${palette.fg};
        background-color: #${palette.surface};
        border-style: solid;
        border-width: 1px;
        background-repeat: no-repeat;
        background-position: center;
        background-size: 22%;
        margin: 8px;
      }

      button:focus,
      button:active,
      button:hover {
        background-color: #${palette.surface2};
        border-color: #${palette.accent};
        outline-style: none;
      }

      #lock {
        background-image: image(url("${icons}/lock.png"));
      }

      #logout {
        background-image: image(url("${icons}/logout.png"));
      }

      #suspend {
        background-image: image(url("${icons}/suspend.png"));
      }

      #hibernate {
        background-image: image(url("${icons}/hibernate.png"));
      }

      #shutdown {
        background-image: image(url("${icons}/shutdown.png"));
      }

      #reboot {
        background-image: image(url("${icons}/reboot.png"));
      }
    '';
  };
}
