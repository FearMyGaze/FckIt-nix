{
  description = "giwrgis' NixOS laptop configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative Doom Emacs integration
    nix-doom-emacs-unstraightened = {
      url = "github:marienz/nix-doom-emacs-unstraightened";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs @ {
      nixpkgs,
      home-manager,
      emacs-overlay,
      nix-doom-emacs-unstraightened,
      ...
    }:
    {
      nixosConfigurations.laptop = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        modules = [
          ./hosts/laptop

          home-manager.nixosModules.home-manager

          {
            nixpkgs.overlays = [
              emacs-overlay.overlays.default
            ];

            nixpkgs.config.allowUnfree = true;

            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-backup";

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
