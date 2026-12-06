{
  config,
  inputs,
  pkgs,
  ...
}: {
  imports = [
    ./modules/git.nix
    ./modules/flameshot.nix
    ./modules/fish.nix
    ./modules/test-wm
    ../nixos/nixvim
  ];

  home.username = "boris";
  home.homeDirectory = "/home/boris";

  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    htop
    tmux
    git
    fastfetch
  ];

  programs.home-manager.enable = true;
}
