# nix-system-modules/modules/nsTailscale/default.nix
{
  config,
  lib,
  systemInfo ? null,
  ...
}:
with lib; let
  cfg = config.nsModules.nsTailscale;
in {
  options.nsModules.nsTailscale = {
    enable = mkEnableOption "Tailscale mesh networking daemon";

    port = mkOption {
      type = types.port;
      default = 41641;
      description = "The UDP port for the Tailscale daemon to listen on for peer traffic.";
    };

    interfaceName = mkOption {
      type = types.str;
      default = "tailscale0";
      description = "Name of the Tailscale network interface.";
    };

    trusted = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to mark the Tailscale interface as trusted (accept all incoming traffic). Defaults to false for strict port security.";
    };

    allowedTCPPorts = mkOption {
      type = types.listOf types.port;
      default = [];
      description = "List of TCP ports to allow on the Tailscale interface.";
    };

    allowedUDPPorts = mkOption {
      type = types.listOf types.port;
      default = [];
      description = "List of UDP ports to allow on the Tailscale interface.";
    };

    loginServer = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Tailscale or Headscale login coordination server URL (e.g. https://headscale.example.com).";
    };

    authKeyFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = "Path to the sops-managed secret file containing the pre-auth key for non-interactive tailscale up.";
    };

    extraUpFlags = mkOption {
      type = types.listOf types.str;
      default = [];
      description = "Additional command-line flags to pass to the tailscale up command.";
    };
  };

  config = mkIf cfg.enable {
    services.tailscale = {
      enable = true;
      inherit (cfg) port interfaceName authKeyFile;
      openFirewall = true;
      extraUpFlags =
        cfg.extraUpFlags
        ++ optional (cfg.loginServer != null) "--login-server=${cfg.loginServer}";
    };

    networking.firewall = {
      checkReversePath = "loose";
      trustedInterfaces = mkIf (!cfg.trusted) (mkForce []);
      interfaces.${cfg.interfaceName} = {
        inherit (cfg) allowedTCPPorts allowedUDPPorts;
      };
    };

    boot.kernel.sysctl."net.ipv4.ip_forward" = mkDefault 1;

    # Impermanence state persistence for Tailscale node credentials
    environment.persistence = mkIf (systemInfo
      != null
      && config.nsModules ? nsPersistence
      && config.nsModules.nsPersistence.enable
      && config.nsModules.nsPersistence.enableImpermanence) {
      "${systemInfo.persistStateDir}".directories = [
        "/var/lib/tailscale"
      ];
    };
  };
}
