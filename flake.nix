{
  description = "ПОШЛА НАХУЙ ШВАЛЬ ЕБАНАЯ";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    catppuccin.url = "github:catppuccin/nix";
    nix-flatpak.url = "github:gmodena/nix-flatpak";

    nixvim.url = "github:nix-community/nixvim";
    prismalauncher.url = "github:Diegiwg/PrismLauncher-Cracked";

    yandex-browser.url = "github:miuirussia/yandex-browser.nix";

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };
  outputs =
    {
      nixpkgs,
      home-manager,
      catppuccin,
      nix-flatpak,
      nixvim,
      prismalauncher,
      ...
    }@inputs:
    {
      nixosConfigurations.AZERTY = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };

        system = "x86_64-linux";

        modules = [
          ./configuration.nix

          nix-flatpak.nixosModules.nix-flatpak

          {
            nixpkgs.config.allowUnfree = true;
          }

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;

            home-manager = {
              extraSpecialArgs = { inherit inputs; };
              users.boris = {
                imports = [
                  nixvim.homeManagerModules.nixvim
                  catppuccin.homeManagerModules.catppuccin
                  ./home-manager/home.nix
                ];
              };
            };
          }
        ];
      };
    };
}
