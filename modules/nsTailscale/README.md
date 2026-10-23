# nsTailscale Module

Deploys and configures the nsTailscale module.

## Additional Instructions & Links

nix-system-modules/modules/nsTailscale/default.nix

## Overview

This module is configured using `nsModules.nsTailscale` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
nsModules.nsTailscale = {
  enable = true;
  acceptDns = true;
  allowedTCPPorts = [ ];
  allowedUDPPorts = [ ];
  authKeyFile = config.sops.secrets."nsTailscale/auth_key_file".path;
  autoHeal = true;
  extraUpFlags = [ ];
  interfaceName = "tailscale0";
  loginServer = "value";
  port = 41641;
  trusted = false;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `acceptDns` | `bool` | `true` | Whether tailscaled may manage DNS (MagicDNS) on this host. Applied on every start via `tailscale set`, so it overrides preferences saved by a manual `tailscale up`. With the Headscale server setting `override_local_dns = false`, this only adds a split route for the tailnet base domain and the host keeps using its configured nameservers. |
| `allowedTCPPorts` | `port` | `[ ]` | List of TCP ports to allow on the Tailscale interface. |
| `allowedUDPPorts` | `port` | `[ ]` | List of UDP ports to allow on the Tailscale interface. |
| `authKeyFile` | `null or path` | `null` | Path to the sops-managed secret file containing the pre-auth key for non-interactive tailscale up. |
| `autoHeal` | `bool` | `true` | Whether to enable a periodic health watchdog to automatically restart tailscaled if it gets stuck in an uninitialized or NoState error state. |
| `extraUpFlags` | `listOf str` | `[ ]` | Additional command-line flags to pass to the tailscale up command. |
| `interfaceName` | `str` | `"tailscale0"` | Name of the Tailscale network interface. |
| `loginServer` | `null or str` | `null` | Tailscale or Headscale login coordination server URL (e.g. https://headscale.example.com). |
| `port` | `port` | `41641` | The UDP port for the Tailscale daemon to listen on for peer traffic. |
| `trusted` | `bool` | `false` | Whether to mark the Tailscale interface as trusted (accept all incoming traffic). Defaults to false for strict port security. |

