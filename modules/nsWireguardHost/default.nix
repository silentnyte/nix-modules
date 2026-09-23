# nix-system-modules/modules/nsWireguardHost/default.nix
{
  config,
  lib,
  ...
}:
with lib; let
  cfg = config.nsModules.nsWireguardHost;
in {
  options.nsModules.nsWireguardHost = {
    enable = mkEnableOption "Host-level WireGuard VPN Interface";

    ips = mkOption {
      type = types.listOf types.str;
      description = "The IP address(es) to assign to the host's WireGuard interface (wg0).";
    };

    listenPort = mkOption {
      type = types.port;
      description = "The UDP port for the host WireGuard interface to listen on.";
    };

    privateKeyFile = mkOption {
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

    trusted = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to mark wg0 as a trusted interface (accept all traffic). Defaults to false for security.";
    };
  };

  config = mkIf cfg.enable {
    networking.wireguard.interfaces.wg0 = {
      inherit (cfg) ips listenPort privateKeyFile;
      peers =
        map (peer: {
          inherit (peer) publicKey allowedIPs endpoint persistentKeepalive;
        })
        cfg.peers;
    };

    networking.firewall = {
      allowedUDPPorts = [cfg.listenPort];
      trustedInterfaces = optional cfg.trusted "wg0";
    };

    # Required for Podman bridge traffic to be forwarded through wg0
    boot.kernel.sysctl."net.ipv4.ip_forward" = mkDefault 1;
  };
}
