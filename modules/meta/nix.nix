# Nix itself, the same on every machine.
{ ... }: {
  flake.nixosModules.nix = { pkgs, ... }: {
    nixpkgs.config.allowUnfree = true;

    nix = {
      settings = {
        experimental-features = [ "nix-command" "flakes" ];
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
