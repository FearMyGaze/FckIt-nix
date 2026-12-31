{
  description = "giwrgis' NixOS laptop configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative Doom Emacs integration
    nix-doom-emacs-unstraightened = {
      url = "github:marienz/nix-doom-emacs-unstraightened";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        doomdir.url = "./home/giwrgis/doom.d";
      };
    };

    # Sway LockScreen
    swaywardlock = {
      url = "github:swayward-wm/swaywardlock";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    claude-desktop.url = "github:danielbodart/claude-desktop";
  };

  outputs =
    inputs @ {
      nixpkgs,
      home-manager,
      nix-doom-emacs-unstraightened,
      claude-desktop,
      ...
    }:
    {
        nixosConfigurations.laptop = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";

          specialArgs = {
            inherit inputs;
          };

          modules = [
            ./hosts/laptop

            home-manager.nixosModules.home-manager

            {
              nixpkgs.config.allowUnfree = true;

              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "hm-backup";

              home-manager.extraSpecialArgs = {
                  inherit inputs;
                };

              # Make the Doom Emacs Home Manager module available.
              home-manager.sharedModules = [
                nix-doom-emacs-unstraightened.homeModule
              ];

              home-manager.users.giwrgis = import ./home/giwrgis;
            }
          ];
        };

    };
}
