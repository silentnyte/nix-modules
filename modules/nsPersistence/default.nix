{
  config,
  lib,
  ...
}:
with lib; let
  cfg = config.nsModules.nsPersistence;
  defaultGroup = "users";

  persistEntryType = types.either types.str types.attrs;

  userPersistSubmodule = types.submodule {
    options = {
      directories = mkOption {
        type = types.listOf persistEntryType;
        default = [];
        description = "User directories relative to home to persist.";
      };
      files = mkOption {
        type = types.listOf persistEntryType;
        default = [];
        description = "User files relative to home to persist.";
      };
    };
  };

  mkTierOptions = tierName: defaultDir: {
    dir = mkOption {
      type = types.str;
      default = defaultDir;
      description = "Root directory for the persistent ${tierName} tier.";
    };
    directories = mkOption {
      type = types.listOf persistEntryType;
      default = [];
      description = "System directories (strings or impermanence attrsets with user/group/mode) persisted under the ${tierName} tier.";
    };
    files = mkOption {
      type = types.listOf persistEntryType;
      default = [];
      description = "System files (strings or impermanence attrsets) persisted under the ${tierName} tier.";
    };
    users = mkOption {
      type = types.attrsOf userPersistSubmodule;
      default = {};
      description = "Per-user directories and files persisted under the ${tierName} tier.";
    };
  };

  tierDir = tier:
    if tier == "state"
    then cfg.state.dir
    else cfg.storage.dir;

  resolveSource = m:
    if hasPrefix "/" m.source
    then m.source
    else "${tierDir m.tier}/${m.source}";

  # Fall back cleanly during attrset key evaluation so assertions report missing users instead of raw attribute errors
  userHome = u: (config.users.users.${u} or {}).home or "/home/${u}";
  relHome = u: removePrefix "/" (userHome u);

  hasStoragePersist =
    cfg.storage.directories
    != []
    || cfg.storage.files != []
    || cfg.storage.users != {};
in {
  options.nsModules.nsPersistence = {
    enable = mkEnableOption "Two-tier system, user, and container stack persistence mapping";

    enableImpermanence = mkOption {
      type = types.bool;
      default = true;
      description = "Enable NixOS impermanence for system files and user home directories.";
    };

    users = mkOption {
      type = types.listOf types.str;
      default = [];
      description = "Users whose home directories and .ssh folders are managed by persistence rules.";
    };

    state = mkTierOptions "state" "/persist/state";

    storage = mkTierOptions "storage" "/persist/storage";

    bindMounts = mkOption {
      type = types.attrsOf (types.submodule {
        options = {
          tier = mkOption {
            type = types.enum ["state" "storage"];
            default = "storage";
            description = "Persistence tier backing this bind mount.";
          };
          source = mkOption {
            type = types.str;
            description = "Backing directory path (relative to the tier root, or absolute).";
          };
          owner = mkOption {
            type = types.str;
            default = "root";
            description = "Owner user for the backing directory tmpfiles rule.";
          };
          group = mkOption {
            type = types.str;
            default = defaultGroup;
            description = "Owner group for the backing directory tmpfiles rule.";
          };
          mode = mkOption {
            type = types.str;
            default = "0755";
            description = "Permission mode for the backing directory tmpfiles rule.";
          };
        };
      });
      default = {};
      description = "Generic bind mounts from persistence tiers into host paths (works even when enableImpermanence is false).";
    };

    stacks = {
      users = mkOption {
        type = types.listOf types.str;
        default = [];
        description = "Users with rootless container stacks requiring ~/stacks/{data,config} (and ~/stacks/media when media.enable is true) bind mounts and container state persistence.";
      };
    };

    media = {
      enable = mkEnableOption "Persistent media directory and bind mounts";

      dir = mkOption {
        type = types.str;
        default = "${cfg.storage.dir}/media";
        defaultText = literalExpression ''"''${config.nsModules.nsPersistence.storage.dir}/media"'';
        description = "Backing directory for persistent media libraries.";
      };

      owner = mkOption {
        type = types.str;
        default =
          if cfg.stacks.users != []
          then head cfg.stacks.users
          else "root";
        defaultText = literalExpression ''if config.nsModules.nsPersistence.stacks.users != [] then head config.nsModules.nsPersistence.stacks.users else "root"'';
        description = "Owner user for the persistent media directory.";
      };

      mountAtRoot = mkOption {
        type = types.bool;
        default = true;
        description = "Also bind-mount media.dir at /media for convenience.";
      };
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = all (u: elem u cfg.users) cfg.stacks.users;
        message = "nsModules.nsPersistence: every user in stacks.users must also be listed in users (missing: ${concatStringsSep ", " (subtractLists cfg.users cfg.stacks.users)}).";
      }
      {
        assertion = all (u: config.users.users ? ${u}) (unique (cfg.users ++ cfg.stacks.users));
        message = "nsModules.nsPersistence: all persistence users must be defined in users.users (missing: ${concatStringsSep ", " (filter (u: !(config.users.users ? ${u})) (unique (cfg.users ++ cfg.stacks.users)))}).";
      }
    ];

    # Base OS state entries merged with module/host declarations
    nsModules.nsPersistence = {
      state = {
        directories =
          [
            "/var/lib/nixos"
            "/var/lib/systemd/coredump"
          ]
          ++ optional (config.hardware.bluetooth.enable or false) "/var/lib/bluetooth";

        files = [
          "/etc/machine-id"
          "/etc/ssh/ssh_host_ed25519_key"
          "/etc/ssh/ssh_host_rsa_key"
        ];

        users = genAttrs cfg.users (u: {
          directories =
            [".ssh"]
            ++ optional (elem u cfg.stacks.users) {
              directory = ".local/share/containers";
              mode = "0700";
            };
        });
      };

      # Compose stack and media bind mounts into the generic bindMounts registry
      bindMounts =
        (listToAttrs (concatMap (u:
          [
            {
              name = "${userHome u}/stacks/data";
              value = {
                tier = "state";
                source = "${relHome u}/stacks/data";
                owner = u;
              };
            }
            {
              name = "${userHome u}/stacks/config";
              value = {
                tier = "storage";
                source = "${relHome u}/stacks/config";
                owner = u;
              };
            }
          ]
          ++ optional cfg.media.enable {
            name = "${userHome u}/stacks/media";
            value = {
              tier = "storage";
              source = cfg.media.dir;
              owner = cfg.media.owner;
            };
          })
        cfg.stacks.users))
        // optionalAttrs (cfg.media.enable && cfg.media.mountAtRoot) {
          "/media" = {
            tier = "storage";
            source = cfg.media.dir;
            owner = cfg.media.owner;
          };
        };
    };

    # NixOS Impermanence Mapping (state always when enabled; storage only when populated)
    environment.persistence = mkIf cfg.enableImpermanence (
      {
        "${cfg.state.dir}" = {
          hideMounts = true;
          inherit (cfg.state) directories files;
          users = mapAttrs (_: u: {inherit (u) directories files;}) cfg.state.users;
        };
      }
      // optionalAttrs hasStoragePersist {
        "${cfg.storage.dir}" = {
          hideMounts = true;
          inherit (cfg.storage) directories files;
          users = mapAttrs (_: u: {inherit (u) directories files;}) cfg.storage.users;
        };
      }
    );

    # Systemd tmpfiles rules for tier roots, user homes, stacks, and generic bind mounts
    systemd.tmpfiles.rules = unique (
      [
        "d ${cfg.state.dir} 0755 root root -"
        "d ${cfg.storage.dir} 0755 root root -"
      ]
      ++ optionals cfg.media.enable [
        "d ${cfg.media.dir} 0755 ${cfg.media.owner} ${defaultGroup} -"
      ]
      ++ (concatMap (u: [
          "d ${cfg.state.dir}/${relHome u} 0755 ${u} ${defaultGroup} -"
          "d ${cfg.storage.dir}/${relHome u} 0755 ${u} ${defaultGroup} -"
          "d ${userHome u} 0700 ${u} ${defaultGroup} -"
          "d ${userHome u}/.ssh 0700 ${u} ${defaultGroup} -"
        ])
        cfg.users)
      ++ (concatMap (u: [
          "d ${cfg.state.dir}/${relHome u}/stacks 0755 ${u} ${defaultGroup} -"
          "d ${cfg.storage.dir}/${relHome u}/stacks 0755 ${u} ${defaultGroup} -"
          "d ${userHome u}/stacks 0755 ${u} ${defaultGroup} -"
        ])
        cfg.stacks.users)
      ++ (mapAttrsToList (_: m: "d ${resolveSource m} ${m.mode} ${m.owner} ${m.group} -") cfg.bindMounts)
    );

    # Bind mounts linking target paths to persistence tier roots
    fileSystems =
      (mapAttrs (_: m: {
          device = resolveSource m;
          fsType = "none";
          options = ["bind" "nofail" "x-systemd.requires-mounts-for=${resolveSource m}"];
        })
        cfg.bindMounts)
      // optionalAttrs cfg.enableImpermanence {
        "${cfg.state.dir}".neededForBoot = mkDefault true;
        "${cfg.storage.dir}".neededForBoot = mkDefault true;
      };
  };
}
