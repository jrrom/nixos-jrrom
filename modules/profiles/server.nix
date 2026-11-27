{ self, ... }: {
  flake.nixosModules.server = { ... }: {
    imports = with self.nixosModules; [
      openssh
    ];

    boot.loader.systemd-boot.configurationLimit = 5;
    security.sudo.wheelNeedsPassword = false;
  };
}
