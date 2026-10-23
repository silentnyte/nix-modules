{
  config,
  lib,
  systemInfo,
  ...
}:
with lib; let
  cfg = config.nsModules.nsPersistence;
  defaultGroup = "users";
in {
  options.nsModules.nsPersistence = {
    enable = mkEnableOption "Universal Quadlet and system impermanence mapping";

    enableImpermanence = mkOption {
      type = types.bool;
      default = true;
      description = "Enable NixOS impermanence for system files and user home directories.";
    };

    quadletUsers = mkOption {
      type = types.listOf types.str;
      default =
        filter (
          u:
            (config ? home-manager && config.home-manager ? users)
            && (config.home-manager.users ? ${u})
            && ((config.home-manager.users.${u}.hmModules.hmQuadletNix.enable or false) == true)
        )
        systemInfo.users;
      description = "Users with hmQuadletNix enabled who require stack directory persistence and bind-mounts.";
    };

    extraDirectories = mkOption {
      type = types.listOf types.str;
      default = [];
      description = "Extra system directories to persist under impermanence.";
    };

    extraFiles = mkOption {
      type = types.listOf types.str;
      default = [];
      description = "Extra system files to persist under impermanence.";
    };
  };

  config = mkIf cfg.enable {
    # NixOS Impermanence System & User Home Mapping
    environment.persistence = mkIf cfg.enableImpermanence {
      "${systemInfo.persistStateDir}" = {
        hideMounts = true;
        directories =
          [
            "/var/lib/nixos"
            "/var/lib/bluetooth"
            "/var/lib/systemd/coredump"
          ]
          ++ cfg.extraDirectories;
        files =
          [
            "/etc/machine-id"
            "/etc/ssh/ssh_host_ed25519_key"
            "/etc/ssh/ssh_host_rsa_key"
          ]
          ++ cfg.extraFiles;
        users = genAttrs systemInfo.users (u: {
          directories =
            [
              ".ssh"
            ]
            ++ optional (u == "vops") ".local/share/keyrings"
            ++ optional (elem u cfg.quadletUsers) {
              directory = ".local/share/containers";
              mode = "0700";
            };
        });
      };
    };

    # Systemd tmpfiles rules for storage paths & user directories
    systemd.tmpfiles.rules =
      [
        "d ${systemInfo.persistStateDir} 0755 root root -"
        "d ${systemInfo.persistStorageDir} 0755 root root -"
        "d ${systemInfo.persistMediaDir} 0755 vops ${defaultGroup} -"
        "d ${systemInfo.persistBackupDir} 0755 root root -"
        "d ${systemInfo.persistBackupDir}/dumps 0750 vops ${defaultGroup} -"
      ]
      ++ optional (config.services ? borgbackup && config.services.borgbackup ? repos && config.services.borgbackup.repos != {})
      "d ${systemInfo.persistBackupDir}/repos 0750 borg borg -"
      ++ (concatMap (u: [
          "d ${systemInfo.persistStateDir}/home/${u} 0755 ${u} ${defaultGroup} -"
          "d ${systemInfo.persistStorageDir}/home/${u} 0755 ${u} ${defaultGroup} -"
          "d ${systemInfo.homeRootDir}/${u} 0755 ${u} ${defaultGroup} -"
          "d ${systemInfo.homeRootDir}/${u}/.ssh 0700 ${u} ${defaultGroup} -"
        ])
        systemInfo.users)
      ++ (concatMap (u: [
          "d ${systemInfo.persistStateDir}/home/${u}/stacks 0755 ${u} ${defaultGroup} -"
          "d ${systemInfo.persistStateDir}/home/${u}/stacks/data 0755 ${u} ${defaultGroup} -"
          "d ${systemInfo.persistStorageDir}/home/${u}/stacks 0755 ${u} ${defaultGroup} -"
          "d ${systemInfo.persistStorageDir}/home/${u}/stacks/config 0755 ${u} ${defaultGroup} -"
          "d ${systemInfo.homeRootDir}/${u}/stacks 0755 ${u} ${defaultGroup} -"
        ])
        cfg.quadletUsers);

    # Bind-mounts linking user home paths to physical state/storage pools
    fileSystems =
      listToAttrs (concatMap (u: [
          {
            name = "${systemInfo.homeRootDir}/${u}/stacks/data";
            value = {
              device = "${systemInfo.persistStateDir}/home/${u}/stacks/data";
              options = ["bind" "nofail" "x-systemd.requires=${systemInfo.persistStateDir}"];
            };
          }
          {
            name = "${systemInfo.homeRootDir}/${u}/stacks/config";
            value = {
              device = "${systemInfo.persistStorageDir}/home/${u}/stacks/config";
              options = ["bind" "nofail" "x-systemd.requires=${systemInfo.persistStorageDir}"];
            };
          }
        ])
        cfg.quadletUsers)
      // {
        "/media" = {
          device = "${systemInfo.persistMediaDir}";
          options = ["bind" "nofail" "x-systemd.requires=${systemInfo.persistStorageDir}"];
        };
      }
      // optionalAttrs cfg.enableImpermanence {
        "${systemInfo.persistStateDir}".neededForBoot = mkDefault true;
        "${systemInfo.persistStorageDir}".neededForBoot = mkDefault true;
      };
  };
}
