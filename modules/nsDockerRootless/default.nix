# > [!NOTE]
# > Unused module
{
  lib,
  config,
  ...
}:
with lib; let
  cfg = config.nsModules.nsDockerRootless;
in {
  options.nsModules.nsDockerRootless = {
    enable = mkEnableOption "Rootless Docker daemon";
  };

  config = mkIf cfg.enable {
    virtualisation.docker = {
      enable = true;
      rootless = {
        enable = mkDefault true;
        setSocketVariable = mkDefault true;
      };
    };
  };
}
