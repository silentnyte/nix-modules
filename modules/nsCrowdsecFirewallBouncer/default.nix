{
  lib,
  pkgs,
  config,
  ...
}:
with lib; let
  cfg = config.nsModules.nsCrowdsecFirewallBouncer;
  apiUrl = removeSuffix "/" cfg.apiUrl;
in {
  options.nsModules.nsCrowdsecFirewallBouncer = {
    enable = mkEnableOption "CrowdSec firewall bouncer for nftables threat blocking";

    apiKey = mkOption {
      type = types.path;
      description = "Path to the sops-managed CrowdSec bouncer API key secret file.";
    };

    apiUrl = mkOption {
      type = types.str;
      default = "http://127.0.0.1:8080";
      description = "URL of the local CrowdSec LAPI server.";
    };

    mode = mkOption {
      type = types.str;
      default = "nftables";
      description = "Firewall mode to use (nftables or iptables).";
    };
  };

  config = mkIf cfg.enable {
    services.crowdsec-firewall-bouncer = {
      enable = true;
      registerBouncer.enable = false;
      createRulesets = false;
      secrets.apiKeyPath = cfg.apiKey;
      settings = {
        api_url = cfg.apiUrl;
        inherit (cfg) mode;
        nftables = {
          ipv4 = {
            enabled = true;
            set-only = false;
            table = "crowdsec";
            chain = "crowdsec-chain";
            priority = -10;
          };
          ipv6 = {
            enabled = true;
            set-only = false;
            table = "crowdsec6";
            chain = "crowdsec6-chain";
            priority = -10;
          };
        };
      };
    };

    systemd.services.crowdsec-firewall-bouncer = {
      after = ["network-online.target"];
      wants = ["network-online.target"];
      preStart = ''
        echo "Waiting for CrowdSec LAPI at ${apiUrl} to be ready..."
        for i in $(seq 1 30); do
          CODE=$(${pkgs.curl}/bin/curl -skL --connect-timeout 2 --max-time 3 -o /dev/null -w "%{http_code}" "${apiUrl}/health" 2>/dev/null || true)
          if [ -z "$CODE" ] || [ "$CODE" = "000" ]; then
            CODE=$(${pkgs.curl}/bin/curl -skL --connect-timeout 2 --max-time 3 -o /dev/null -w "%{http_code}" "${apiUrl}/v1/heartbeat" 2>/dev/null || true)
          fi
          if [ -n "$CODE" ] && [ "$CODE" -ge 200 ] 2>/dev/null && [ "$CODE" -le 499 ] 2>/dev/null; then
            echo "CrowdSec LAPI is ready (HTTP $CODE)."
            exit 0
          fi
          sleep 2
        done
        echo "Warning: CrowdSec LAPI at ${apiUrl} not responding after 60s, proceeding anyway." >&2
      '';
      serviceConfig = {
        Restart = "on-failure";
        RestartSec = "5s";
        TimeoutStartSec = "90s";
      };
    };

    environment.systemPackages = [pkgs.nftables];
  };
}
