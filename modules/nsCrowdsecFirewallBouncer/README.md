# nsCrowdsecFirewallBouncer Module

Deploys and configures the nsCrowdsecFirewallBouncer module.

## Overview

This module is configured using `nsModules.nsCrowdsecFirewallBouncer` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
nsModules.nsCrowdsecFirewallBouncer = {
  enable = true;
  apiKey = config.sops.secrets."nsCrowdsecFirewallBouncer/api_key".path;
  apiUrl = "http://127.0.0.1:8080";
  mode = "nftables";
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `apiKey` | `path` | `None` | Path to the sops-managed CrowdSec bouncer API key secret file. |
| `apiUrl` | `str` | `"http://127.0.0.1:8080"` | URL of the local CrowdSec LAPI server. |
| `mode` | `str` | `"nftables"` | Firewall mode to use (nftables or iptables). |

