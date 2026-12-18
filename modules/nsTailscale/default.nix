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
      description = "List of TCP ports to allow from any peer on the Tailscale interface.";
    };

    peerRules = mkOption {
      type = types.listOf (types.submodule {
        options = {
          sourceIP = mkOption {
            type = types.str;
            description = "Tailscale peer IP or CIDR permitted by this rule.";
          };
          tcpPorts = mkOption {
            type = types.listOf types.port;
            default = [];
            description = "TCP ports allowed from this Tailscale peer.";
          };
          udpPorts = mkOption {
            type = types.listOf types.port;
            default = [];
            description = "UDP ports allowed from this Tailscale peer.";
          };
        };
      });
      default = [];
      description = "Source-IP-scoped firewall rules applied on the Tailscale interface.";
    };

    acceptDns = mkOption {
      type = types.bool;
      default = true;
      description = "Whether tailscaled accepts DNS configuration (MagicDNS and Split DNS) from the coordination server.";
    };

    extraSetFlags = mkOption {
      type = types.listOf types.str;
      default = [];
      description = "Additional flags appended to the hardened `tailscale set` defaults on boot/rebuild.";
    };

    extraUpFlags = mkOption {
      type = types.listOf types.str;
      default = [];
      description = "Additional command-line flags passed to `tailscale up` (only applied by NixOS when `services.tailscale.authKeyFile` is set).";
    };
  };

  config = mkIf cfg.enable (let
    tsIf = config.services.tailscale.interfaceName;
    isV6 = s: hasInfix ":" s;
    renderNftRule = rule: let
      addrMatch =
        if isV6 rule.sourceIP
        then "ip6 saddr ${rule.sourceIP}"
        else "ip saddr ${rule.sourceIP}";
      fmtPorts = ports: "{ ${concatStringsSep ", " (map toString ports)} }";
    in
      optional (rule.tcpPorts != []) ''iifname "${tsIf}" ${addrMatch} tcp dport ${fmtPorts rule.tcpPorts} accept comment "tailscale-peer"''
      ++ optional (rule.udpPorts != []) ''iifname "${tsIf}" ${addrMatch} udp dport ${fmtPorts rule.udpPorts} accept comment "tailscale-peer"'';
    renderIptRule = rule: let
      bin =
        if isV6 rule.sourceIP
        then "ip6tables"
        else "iptables";
    in
      map (p: ''${bin} -A nixos-fw -i ${tsIf} -s ${rule.sourceIP} -p tcp --dport ${toString p} -m comment --comment "tailscale-peer" -j nixos-fw-accept'') rule.tcpPorts
      ++ map (p: ''${bin} -A nixos-fw -i ${tsIf} -s ${rule.sourceIP} -p udp --dport ${toString p} -m comment --comment "tailscale-peer" -j nixos-fw-accept'') rule.udpPorts;
    nftPeerRules = concatLists (map renderNftRule cfg.peerRules);
    iptPeerRules = concatLists (map renderIptRule cfg.peerRules);
  in {
    services.tailscale = {
      enable = true;
      port = mkDefault 41641;
      openFirewall = mkDefault true;
      extraUpFlags =
        cfg.extraUpFlags
        ++ optional (loginServer != null) "--login-server=${loginServer}";
      # Harden tailscaled client posture against a compromised coordination server (Headscale on vps):
      # reject peer-advertised subnet routes and disable Tailscale SSH and webclient
      extraSetFlags = mkDefault (
        [
          "--accept-dns=${boolToString cfg.acceptDns}"
          "--accept-routes=false"
          "--ssh=false"
          "--webclient=false"
        ]
        ++ cfg.extraSetFlags
      );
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
        # Suppress routine per-minute systemd start/finish and healthy check info logs
        LogLevelMax = "warning";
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
      interfaces.${tsIf} = {
        inherit (cfg) allowedTCPPorts;
      };
      extraInputRules = mkIf (config.networking.firewall.backend == "nftables" && nftPeerRules != []) (
        concatStringsSep "\n" nftPeerRules
      );
      extraCommands = mkIf (config.networking.firewall.backend == "iptables" && iptPeerRules != []) (
        concatStringsSep "\n" iptPeerRules + "\n"
      );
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
  });
}
