# nix-system-modules/modules/nsOomd/default.nix
{
  config,
  lib,
  ...
}:
with lib; let
  cfg = config.nsModules.nsOomd;
in {
  options.nsModules.nsOomd = {
    enable = mkEnableOption "systemd-oomd tuning and memory pressure configuration";

    nixDaemonOOMScoreAdjust = mkOption {
      type = types.int;
      default = 350;
      description = ''
        OOMScoreAdjust for nix-daemon.service (higher value makes it killed first under memory pressure).
      '';
    };

    memoryPressureDurationSec = mkOption {
      type = types.str;
      default = "20s";
      description = ''
        Default memory pressure duration before systemd-oomd takes action.
      '';
    };
  };

  config = mkIf cfg.enable {
    systemd = {
      oomd = {
        enable = true;
        enableRootSlice = true;
        enableUserSlices = true;
        enableSystemSlice = true;
        settings.OOM.DefaultMemoryPressureDurationSec = cfg.memoryPressureDurationSec;
      };

      services.nix-daemon.serviceConfig.OOMScoreAdjust = cfg.nixDaemonOOMScoreAdjust;

      tmpfiles.settings."10-oomd-root".w = {
        # Enables storing of the kernel log (including stack trace) into pstore upon a panic or crash.
        "/sys/module/kernel/parameters/crash_kexec_post_notifiers" = {
          age = "-";
          argument = "Y";
        };
      };
    };
  };
}
