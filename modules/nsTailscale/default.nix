# nix-system-modules/modules/nsTailscale/default.nix
{
  config,
  lib,
  pkgs,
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

    acceptDns = mkOption {
      type = types.bool;
      default = true;
      description = ''
        Whether tailscaled may manage DNS (MagicDNS) on this host.
        Applied on every start via `tailscale set`, so it overrides
        preferences saved by a manual `tailscale up`.

        With the Headscale server setting `override_local_dns = false`,
        this only adds a split route for the tailnet base domain and the
        host keeps using its configured nameservers.
      '';
    };

    autoHeal = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to enable a periodic health watchdog to automatically restart tailscaled if it gets stuck in an uninitialized or NoState error state.";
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
      extraSetFlags = ["--accept-dns=${boolToString cfg.acceptDns}"];
    };

    systemd.services.tailscaled = {
      after = ["network-online.target"];
      wants = ["network-online.target"];
    };

    systemd.services.tailscale-heal = mkIf cfg.autoHeal {
      description = "Tailscale Self-Healing Watchdog";
      after = ["network-online.target" "tailscaled.service"];
      wants = ["network-online.target" "tailscaled.service"];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = pkgs.writeShellScript "tailscale-heal" ''
          STATUS=$(${pkgs.tailscale}/bin/tailscale status 2>&1 || true)
          if echo "$STATUS" | grep -qE "unexpected state: NoState|fetch control key: 404"; then
            echo "Tailscale detected in unhealthy state (NoState). Restarting tailscaled..."
            ${pkgs.systemd}/bin/systemctl restart tailscaled.service
          fi
        '';

        # Systemd security hardening
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectControlGroups = true;
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        MemoryDenyWriteExecute = true;
        LockPersonality = true;
        CapabilityBoundingSet = "";
      };
    };

    systemd.timers.tailscale-heal = mkIf cfg.autoHeal {
      description = "Check Tailscale connectivity and heal if stuck";
      wantedBy = ["timers.target"];
      timerConfig = {
        OnBootSec = "3m";
        OnUnitActiveSec = "1m";
      };
    };

    networking.firewall = {
      checkReversePath = "loose";
      # Never drop loopback: the systemd-resolved stub (127.0.0.53) and local services rely on it.
      trustedInterfaces = mkIf (!cfg.trusted) (mkForce ["lo"]);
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
