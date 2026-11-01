{
  config,
  lib,
  ...
}:
with lib; let
  nameMod = "nsTestQuadlet";
  cfg = config.nsModules.${nameMod};
in {
  options.nsModules.${nameMod} = {
    enable = mkEnableOption "Test Quadlet container definition";
  };

  config = mkIf cfg.enable {
    virtualisation.quadlet.containers.${nameMod} = {
      containerConfig = {
        image = "docker.io/library/debian:stable-slim";

        userns = "keep-id";
        user = "1000:100";

        addGroups = [
          "55" # adm
          "62" # systemd-journal
        ];

        volumes = [
          "/var/log/journal:/var/log/journal:ro" # Persistent logs (Read-Only)
          "/run/systemd/journal:/run/systemd/journal:ro" # Runtime logs/socket (Read-Only)
          "/etc/machine-id:/etc/machine-id:ro" # Machine ID (Read-Only)
        ];

        environments = {
          LOG_LEVEL = "INFO";
        };

        # Keep the container alive so we can exec into it
        exec = "/bin/bash -c 'while true; do sleep 30; done'";
      };
    };
  };
}
