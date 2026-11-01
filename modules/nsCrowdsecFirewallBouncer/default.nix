{
  lib,
  pkgs,
  config,
  ...
}:
with lib; let
  cfg = config.nsModules.nsCrowdsecFirewallBouncer;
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
      serviceConfig = {
        Restart = "on-failure";
        RestartSec = "5s";
      };
    };

    environment.systemPackages = [pkgs.nftables];
  };
}
