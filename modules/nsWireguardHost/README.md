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
  allowedIPs = [ ];
  endpoint = "value";
  ips = [ ];
  listenPort = 51842;
  peers = [ ];
  persistentKeepalive = "value";
  privateKeyFile = config.sops.secrets."nsWireguardHost/private_key_file".path;
  publicKey = "value";
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `allowedIPs` | `listOf str` | `None` | The list of IP addresses/subnets routed to this peer. |
| `endpoint` | `nullOr str` | `null` | The peer's endpoint address (host:port). |
| `ips` | `listOf str` | `["10.0.0.1/24"]` | The IP address(es) to assign to the host's WireGuard interface (wg0). |
| `listenPort` | `port` | `51842` | The UDP port for the host WireGuard interface to listen on. |
| `peers` | `listOf submodule` | `null` | The base64 public key of the peer. |
| `persistentKeepalive` | `nullOr int` | `null` | Interval in seconds between keepalive packets. |
| `privateKeyFile` | `path` | `None` | Path to the sops-managed secret file containing the WireGuard private key. |
| `publicKey` | `str` | `None` | The base64 public key of the peer. |

