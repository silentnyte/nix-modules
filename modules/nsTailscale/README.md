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
| `allowedTCPPorts` | `port` | `[ ]` | List of TCP ports to allow on the Tailscale interface. |
| `allowedUDPPorts` | `port` | `[ ]` | List of UDP ports to allow on the Tailscale interface. |
| `authKeyFile` | `null or path` | `null` | Path to the sops-managed secret file containing the pre-auth key for non-interactive tailscale up. |
| `autoHeal` | `bool` | `true` | Whether to enable a periodic health watchdog to automatically restart tailscaled if it gets stuck in an uninitialized or NoState error state. |
| `extraUpFlags` | `listOf str` | `[ ]` | Additional command-line flags to pass to the tailscale up command. |
| `interfaceName` | `str` | `"tailscale0"` | Name of the Tailscale network interface. |
| `loginServer` | `null or string` | `null` | Tailscale or Headscale login coordination server URL (e.g. https://headscale.example.com). |
| `port` | `port` | `41641` | The UDP port for the Tailscale daemon to listen on for peer traffic. |
| `trusted` | `bool` | `false` | Whether to mark the Tailscale interface as trusted (accept all incoming traffic). Defaults to false for strict port security. |

