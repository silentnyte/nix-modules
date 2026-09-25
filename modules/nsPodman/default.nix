{
  config,
  lib,
  pkgs,
  ...
}:
with lib; let
  cfg = config.nsModules.nsPodman;
in {
  options.nsModules.nsPodman = {
    enable = mkEnableOption "Rootless Podman engine with auto-prune garbage collection";
    enableBtrfs = mkOption {
      type = types.bool;
      default = false;
      description = "Enable btrfs storage driver for rootless Podman.";
    };
    # TODO(autoPrune): Should this be protected with backup enabled?
    autoPrune = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Enable daily automated podman system prune garbage collection.";
      };
      dates = mkOption {
        type = types.str;
        default = "03:00";
        description = "Calendar schedule for when podman system prune runs.";
      };
    };
  };

  config = mkIf cfg.enable {
    virtualisation.podman = {
      enable = true;
      dockerCompat = mkDefault true;
      defaultNetwork.settings.dns_enabled = true;
      extraPackages = optional cfg.enableBtrfs pkgs.btrfs-progs;
    };

    boot.kernel.sysctl = {
      "net.ipv4.ip_unprivileged_port_start" = mkDefault 0;
      "net.ipv4.ip_forward" = mkDefault 1;
    };

    # Ensure systemd user services have access to security wrappers (like newuidmap and newgidmap)
    # and system binaries in their default PATH.
    systemd.user.extraConfig = ''
      DefaultEnvironment="PATH=/run/wrappers/bin:/run/current-system/sw/bin:/usr/bin:/bin"
    '';

    systemd.user.services."podman-cleanup" = mkIf cfg.autoPrune.enable {
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.podman}/bin/podman system prune -af";
      };
    };

    systemd.user.timers."podman-cleanup" = mkIf cfg.autoPrune.enable {
      timerConfig = {
        OnCalendar = cfg.autoPrune.dates;
        Persistent = true;
      };
      wantedBy = ["timers.target"];
    };

    # FIXME(podman): Workaround for podman-user-wait-network-online.service
    # <https://github.com/nixos/nixpkgs/issues/498524>
    systemd.services."wait-for-network-marker" = {
      description = "Dummy service to pull in network-online.target for rootless Podman network readiness";
      wantedBy = ["default.target"];
      wants = ["network-online.target"];
      serviceConfig.Type = "oneshot";
      script = "true";
    };
  };
}
