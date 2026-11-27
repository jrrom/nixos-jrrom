{ inputs, config, ... }: {
  flake.nixosModules.shell = { pkgs, ... }: {
    programs.fish = {
      enable = true;
      interactiveShellInit = ''
        set -g fish_greeting
      '';
      generateCompletions = true;
      shellAliases = {
        z    = "zoxide";
        bb   = "busybox";
        terraform-ls = "tofu-ls";
      };
    };

    # Environments
    programs.direnv = {
      enable = true;
      enableFishIntegration = true;
    };

    programs.zoxide = {
      enable = true;
      enableFishIntegration = true;
    };

    programs.bat = {
      enable = true;
    };

    programs.git.enable = true; # identity is per user (modules/users/*.nix)
  };
}
