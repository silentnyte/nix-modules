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
  loginServer =
    if (systemInfo != null && (systemInfo.domain or null) != null)
    then "https://hs.${systemInfo.domain}"
    else null;
in {
  options.nsModules.nsTailscale = {
    enable = mkEnableOption "Tailscale mesh networking daemon";

    allowedTCPPorts = mkOption {
      type = types.listOf types.port;
      default = [];
      description = "List of TCP ports to allow on the Tailscale interface.";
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
      port = mkDefault 41641;
      openFirewall = mkDefault true;
      extraUpFlags =
        cfg.extraUpFlags
        ++ optional (loginServer != null) "--login-server=${loginServer}";
      extraSetFlags = mkDefault ["--accept-dns=true"];
    };

    systemd.services.tailscaled = {
      after = ["network-online.target"];
      wants = ["network-online.target"];
    };

    systemd.services.tailscale-heal = {
      enable = mkDefault true;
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

    systemd.timers.tailscale-heal = {
      enable = mkDefault true;
      description = "Check Tailscale connectivity and heal if stuck";
      wantedBy = ["timers.target"];
      timerConfig = {
        OnBootSec = "3m";
        OnUnitActiveSec = "1m";
      };
    };

    networking.firewall = {
      checkReversePath = mkDefault "loose";
      interfaces.${config.services.tailscale.interfaceName} = {
        inherit (cfg) allowedTCPPorts;
      };
    };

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
