{
  lib,
  config,
  ...
}:
with lib; let
  cfg = config.nsModules.nsDockerRootless;
in {
  options.nsModules.nsDockerRootless = {
    enable = options.mkEnableOption "Docker";
  };

  config = mkIf cfg.enable {
    virtualisation.docker = {
      enable = true;
      rootless = {
        enable = true;
        setSocketVariable = true;
      };
    };
  };
}
