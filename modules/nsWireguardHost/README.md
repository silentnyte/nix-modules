# nsWireguardHost Module

Deploys and configures the nsWireguardHost module.

## Additional Instructions & Links

nix-system-modules/modules/nsWireguardHost/default.nix

## Overview

This module is configured using `nsModules.nsWireguardHost` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
nsModules.nsWireguardHost = {
  enable = true;
  ips = [ ];
  listenPort = 25;
  peers = {
    "entry-name" = {
      allowedIPs = [ ];
      endpoint = "value";
      persistentKeepalive = 25;
      publicKey = "value";
    };
  };
  privateKeyFile = config.sops.secrets."nsWireguardHost/private_key_file".path;
  trusted = false;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `ips` | `listOf str` | `None` | The IP address(es) to assign to the host's WireGuard interface (wg0). |
| `listenPort` | `port` | `None` | The UDP port for the host WireGuard interface to listen on. |
| `peers` | `listOf submodule` | `[ ]` | List of WireGuard peers to connect to this host. |
| `peers.*.allowedIPs` | `listOf str` | `None` | The list of IP addresses/subnets routed to this peer. |
| `peers.*.endpoint` | `null or string` | `null` | The peer's endpoint address (host:port). |
| `peers.*.persistentKeepalive` | `null or signed integer` | `null` | Interval in seconds between keepalive packets. |
| `peers.*.publicKey` | `str` | `None` | The base64 public key of the peer. |
| `privateKeyFile` | `path` | `None` | Path to the sops-managed secret file containing the WireGuard private key. |
| `trusted` | `bool` | `false` | Whether to mark wg0 as a trusted interface (accept all traffic). Defaults to false for security. |

