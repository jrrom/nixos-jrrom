# Storage: disk layout (disko), ZFS, and impermanence.
# / is rolled back to @blank on every boot; only /nix, /home and
# /persistence survive. Pool and dataset names here are used together.
{ pkgs, ... }:
{
  # --- Layout: ESP + encrypted swap + ZFS pool ---
  disko.devices = {
    disk.root = {
      type = "disk";
      device = "/dev/nvme0n1"; # edit for a different drive
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            size = "1G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [
                "umask=0077"
                "dmask=0077"
              ];
            };
          };
          swap = {
            size = "12G";
            content = {
              type = "swap";
              discardPolicy = "once";
              randomEncryption = true;
            };
          };
          zfs = {
            size = "100%";
            content = {
              type = "zfs";
              pool = "zroot";
            };
          };
        };
      };
    };

    zpool.zroot = {
      type = "zpool";
      rootFsOptions = {
        mountpoint = "none";
        compression = "zstd";
        acltype = "posixacl";
        xattr = "sa";
        atime = "off";
        "com.sun:auto-snapshot" = "false";
      };
      options = {
        ashift = "12";
        autotrim = "on";
      };
      datasets = {
        "root" = {
          type = "zfs_fs";
          mountpoint = "/";
          options.mountpoint = "legacy";
          postCreateHook = ''
            zfs snapshot zroot/root@blank
          '';
        };
        "nix" = {
          type = "zfs_fs";
          mountpoint = "/nix";
          options.mountpoint = "legacy";
        };
        "encrypted" = {
          type = "zfs_fs";
          options = {
            mountpoint = "none";
            encryption = "aes-256-gcm";
            keyformat = "passphrase";
            keylocation = "prompt";
          };
        };
        "encrypted/persistence" = {
          type = "zfs_fs";
          mountpoint = "/persistence";
          options.mountpoint = "legacy";
        };
        "encrypted/home" = {
          type = "zfs_fs";
          mountpoint = "/home";
          options.mountpoint = "legacy";
        };
      };
    };
  };

  # --- ZFS ---
  # boot.zfs.devNodes = "/dev/"; # uncomment for a VirtIO disk
  boot = {
    supportedFilesystems = [ "zfs" ];
    initrd.supportedFilesystems = [ "zfs" ];
    zfs.requestEncryptionCredentials = true;
    zfs.forceImportRoot = false;
  };

  services.zfs.autoScrub = {
    enable = true;
    interval = "monthly";
  };

  # --- Impermanence ---
  boot.initrd.systemd.services.rollback = {
    description = "Rollback root filesystem to a pristine state on boot";
    wantedBy = [ "initrd.target" ];
    after = [ "zfs-import-zroot.service" ];
    before = [ "sysroot.mount" ];
    path = [ pkgs.zfs ];
    unitConfig.DefaultDependencies = "no";
    serviceConfig.Type = "oneshot";
    script = ''
      zfs rollback -r zroot/root@blank && echo "rollback complete"
    '';
  };

  fileSystems."/persistence".neededForBoot = true;
  environment.persistence."/persistence" = {
    enable = true;
    hideMounts = true;
    directories = [
      "/etc/NetworkManager/system-connections"
      "/etc/claude-code"
      "/var/db/sudo"
      "/var/lib/AccountsService"
      "/var/lib/NetworkManager"
      "/var/lib/bluetooth"
      "/var/lib/cups"
      "/var/lib/docker"
      "/var/lib/flatpak"
      "/var/lib/libvirt"
      "/var/lib/nixos"
      "/var/lib/systemd/coredump"
      "/var/lib/systemd/rfkill"
      "/var/lib/systemd/timers"
      "/var/lib/tailscale"
      "/var/lib/upower"
      "/var/log"
    ];
    files = [
      "/etc/machine-id"
    ];
  };
}
