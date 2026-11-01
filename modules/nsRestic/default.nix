# > [!NOTE]
# > Unused module
{
  config,
  lib,
  systemInfo,
  ...
}:
with lib; let
  cfg = config.nsModules.nsRestic;

  standardPaths = [
    systemInfo.persistStateDir
    systemInfo.persistStorageDir
  ];

  standardPruneOpts = [
    "--keep-daily 7"
    "--keep-weekly 4"
    "--keep-monthly 12"
  ];
in {
  options.nsModules.nsRestic = {
    enable = mkEnableOption "Restic repository backups for container persistence";

    repositories = mkOption {
      type = types.attrsOf (types.submodule {
        options = {
          repository = mkOption {
            type = types.str;
            description = "Target repository path or URL (e.g. /mnt/backup/restic or s3:https://...).";
          };
          passwordFile = mkOption {
            type = types.path;
            description = "Path to sops secret file containing Restic repository password.";
          };
          credentialsFile = mkOption {
            type = types.nullOr types.path;
            default = null;
            description = "Path to sops secret file containing cloud storage credentials (S3/B2).";
          };
          timerConfig = mkOption {
            type = types.attrs;
            default = {
              OnCalendar = "03:30:00";
              Persistent = true;
            };
            description = "Systemd timer schedule for this backup job.";
          };
          tags = mkOption {
            type = types.listOf types.str;
            default = [];
            description = "Additional Restic tags for snapshots.";
          };
        };
      });
      default = {};
      description = "Attribute set of Restic backup target locations and credentials.";
    };
  };

  config = mkIf (cfg.enable && cfg.repositories != {}) {
    services.restic.backups = mapAttrs (name: repoCfg:
      {
        inherit (repoCfg) repository passwordFile timerConfig;
        paths = standardPaths;
        extraBackupArgs =
          [
            "--tag=${name}"
            "--tag=${config.networking.hostName}"
          ]
          ++ map (t: "--tag=${t}") repoCfg.tags;
        pruneOpts = standardPruneOpts;
      }
      // optionalAttrs (repoCfg.credentialsFile != null) {
        environmentFile = repoCfg.credentialsFile;
      })
    cfg.repositories;
  };
}
