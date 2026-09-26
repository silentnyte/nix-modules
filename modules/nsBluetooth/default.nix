{
  config,
  lib,
  ...
}:
with lib; let
  cfg = config.nsModules.nsBluetooth;
in {
  options.nsModules.nsBluetooth = {
    enable = mkEnableOption "Bluetooth support";

    powerOnBoot = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to power up the default Bluetooth controller on boot.";
    };
  };

  config = mkIf cfg.enable {
    hardware.bluetooth = {
      enable = true;
      inherit (cfg) powerOnBoot;
    };
  };
}
