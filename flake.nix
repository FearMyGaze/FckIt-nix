{
  description = "giwrgis' NixOS laptop configuration";

  inputs = {
    # nixos-unstable is pinned by flake.lock, so it only moves when you run
    # `nix flake update`. For a more conservative setup, use the stable pair:
    #
    #   nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    #   home-manager.url = "github:nix-community/home-manager/release-26.05";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Emacs comes from this overlay, so the exact Emacs version is controlled
    # by flake.lock. Bump it with:
    #
    #   nix flake update emacs-overlay
    #
    # To pin one exact overlay revision instead:
    #
    #   nix flake lock --override-input emacs-overlay \
    #     github:nix-community/emacs-overlay/<git-rev>
    #
    # The package itself is selected in home/giwrgis/dev.nix.
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      emacs-overlay,
      ...
    }:
    {
      nixosConfigurations.laptop = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        modules = [
          ./hosts/laptop

          home-manager.nixosModules.home-manager
          {
            nixpkgs.overlays = [ emacs-overlay.overlays.default ];
            nixpkgs.config.allowUnfree = true;

            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-backup";
            home-manager.users.giwrgis = import ./home/giwrgis;
          }
        ];
      };
    };
}
