# nsCrowdsecFirewallBouncer Module

CrowdSec firewall bouncer for nftables threat blocking.

## Example Configuration

*File: `systems/<host>/configuration.nix`*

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

