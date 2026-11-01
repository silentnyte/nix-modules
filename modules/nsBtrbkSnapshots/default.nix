# > [!NOTE]
# > Unused module
{
  config,
  lib,
  systemInfo,
  ...
}:
with lib; let
  cfg = config.nsModules.nsBtrbkSnapshots;
  relState = removePrefix "/" systemInfo.persistStateDir;
  relStorage = removePrefix "/" systemInfo.persistStorageDir;
in {
  options.nsModules.nsBtrbkSnapshots = {
    enable = mkEnableOption "Btrbk automated snapshots for state and storage subvolumes";
  };

  config = mkIf cfg.enable {
    services.btrbk.instances.local-snapshots = {
      onCalendar = "hourly";
      settings = {
        snapshot_preserve_min = "2d";
        snapshot_preserve = "24h 14d 4w";
        volume."/" = {
          subvolume.${relState} = {
            snapshot_dir = "${relState}/.snapshots";
          };
          subvolume.${relStorage} = {
            snapshot_dir = "${relStorage}/.snapshots";
          };
        };
      };
    };
  };
}
