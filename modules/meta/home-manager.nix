{ inputs, self, ... }: {
  flake.nixosModules.home-manager = { ... }: {
    imports = [ inputs.home-manager.nixosModules.default ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;

      # Every home-manager user gets all of these
      sharedModules = with self.homeModules; [
        { home.stateVersion = "25.05"; }
      ];
    };
  };
}
