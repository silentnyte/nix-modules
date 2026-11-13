{
  config,
  lib,
  pkgs,
  options,
  ...
}:
with lib; let
  cfg = config.nsModules.nsPodman;

  hmUsers =
    if options ? home-manager
    then config.home-manager.users
    else {};

  wslSocketPorts = map (u: u.hmModules.hmPodman.wslSocketPort) (
    filter (
      u:
        (u.hmModules.hmPodman.enable or false)
        && (u.hmModules.hmPodman.enableWslSocket or false)
    ) (attrValues hmUsers)
  );
in {
  options.nsModules.nsPodman = {
    enable = mkEnableOption "Rootless Podman engine";

    enableBtrfs = mkOption {
      type = types.bool;
      default = false;
      description = "Enable btrfs storage driver support for Podman.";
    };

    enableQuadlet = mkOption {
      type = types.bool;
      default = false;
      description = "Enable Quadlet Nix system-level service generation for rootful containers.";
    };

    autoPrune = mkOption {
      type = types.nullOr (types.enum ["daily" "weekly"]);
      default = null;
      description = "Schedule for periodically pruning unused system-level Podman resources, or null to disable.";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = length wslSocketPorts == length (unique wslSocketPorts);
        message = "Multiple Home Manager users have hmModules.hmPodman.enableWslSocket enabled on the same wslSocketPort (${concatMapStringsSep ", " toString wslSocketPorts}). Disable enableWslSocket or assign distinct ports.";
      }
    ];

    virtualisation.podman = {
      enable = true;
      dockerCompat = mkDefault true;
      defaultNetwork.settings.dns_enabled = true;
      extraPackages = optional cfg.enableBtrfs pkgs.btrfs-progs;
      autoPrune = mkIf (cfg.autoPrune != null) {
        enable = mkDefault true;
        dates = mkDefault cfg.autoPrune;
      };
    };

    virtualisation.containers.containersConf.settings.network.dns_bind_port = mkDefault 1153;

    virtualisation.quadlet = mkIf cfg.enableQuadlet {
      enable = mkDefault true;
      autoEscape = mkDefault true;
    };

    boot.kernel.sysctl = {
      "net.ipv4.ip_unprivileged_port_start" = mkDefault 0;
    };

    # Ensure systemd user services have access to security wrappers (like newuidmap and newgidmap)
    # and system binaries in their default PATH.
    systemd.user.extraConfig = ''
      DefaultEnvironment="PATH=/run/wrappers/bin:/run/current-system/sw/bin:/usr/bin:/bin"
    '';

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
