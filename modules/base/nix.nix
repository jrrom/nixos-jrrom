{ ... }:
{
  flake.nixosModules.base = { pkgs, ... }: {
    nixpkgs.config.allowUnfree = true;

    # Lix instead of CppNix, plus the tools that must match it
    nixpkgs.overlays = [
      (final: prev: {
        inherit (prev.lixPackageSets.stable)
          nixpkgs-review
          nix-eval-jobs
          nix-fast-build
          colmena
          ;
      })
    ];

    nix = {
      package = pkgs.lixPackageSets.stable.lix;

      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        trusted-users = [ "root" ]; # each user module adds itself if needed
      };

      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 14d";
      };
      optimise.automatic = true;

      # No channels: <nixpkgs> and `nix-shell -p` use this flake's locked nixpkgs
      channel.enable = false;
    };
  };
}
