# > [!NOTE]
# > Unused module
{
  lib,
  pkgs,
  config,
  ...
}:
with lib; let
  cfg = config.nsModules.nsDockerRootless;
in {
  options.nsModules.nsDockerRootless = {
    enable = mkEnableOption "Rootless Docker daemon";

    package = mkOption {
      type = types.package;
      default = pkgs.docker_29;
      description = "The Docker package to use for the rootless Docker daemon.";
    };
  };

  config = mkIf cfg.enable {
    virtualisation.docker = {
      enable = true;
      inherit (cfg) package;
      rootless = {
        enable = mkDefault true;
        inherit (cfg) package;
        setSocketVariable = mkDefault true;
      };
    };
  };
}
