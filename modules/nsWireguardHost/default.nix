# nix-system-modules/modules/nsWireguardHost/default.nix
{
  config,
  lib,
  systemInfo ? null,
  ...
}:
with lib; let
  cfg = config.nsModules.nsWireguardHost;
  ips = optional (systemInfo != null && (systemInfo.wgIP or null) != null) "${systemInfo.wgIP}/24";
in {
  options.nsModules.nsWireguardHost = {
    enable = mkEnableOption "Host-level WireGuard VPN Interface";

    privateKey = mkOption {
      type = types.path;
      description = "Path to the sops-managed secret file containing the WireGuard private key.";
    };

    peers = mkOption {
      type = types.listOf (types.submodule {
        options = {
          publicKey = mkOption {
            type = types.str;
            description = "The base64 public key of the peer.";
          };
          allowedIPs = mkOption {
            type = types.listOf types.str;
            description = "The list of IP addresses/subnets routed to this peer.";
          };
          endpoint = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "The peer's endpoint address (host:port).";
          };
          persistentKeepalive = mkOption {
            type = types.nullOr types.int;
            default = null;
            description = "Interval in seconds between keepalive packets.";
          };
        };
      });
      default = [];
      description = "List of WireGuard peers to connect to this host.";
    };
  };

  config = mkIf cfg.enable {
    networking.wireguard.interfaces.wg0 = {
      ips = mkDefault ips;
      listenPort = mkDefault 51842;
      privateKeyFile = cfg.privateKey;
      peers =
        map (peer: {
          inherit (peer) publicKey allowedIPs endpoint persistentKeepalive;
        })
        cfg.peers;
    };

    networking.firewall.allowedUDPPorts =
      optional (config.networking.wireguard.interfaces.wg0.listenPort != null)
      config.networking.wireguard.interfaces.wg0.listenPort;
  };
}
