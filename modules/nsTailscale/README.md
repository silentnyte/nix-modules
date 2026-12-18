# nsTailscale Module

Tailscale mesh networking daemon.

## Example Configuration

*File: `systems/<host>/configuration.nix`*

```nix
nsModules.nsTailscale = {
  enable = true;
  acceptDns = true;
  allowedTCPPorts = [ ];
  extraSetFlags = [ ];
  extraUpFlags = [ ];
  peerRules = {
    "entry-name" = {
      sourceIP = "value";
      tcpPorts = [ ];
      udpPorts = [ ];
    };
  };
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `acceptDns` | `bool` | `true` | Whether tailscaled accepts DNS configuration (MagicDNS and Split DNS) from the coordination server. |
| `allowedTCPPorts` | `port` | `[ ]` | List of TCP ports to allow from any peer on the Tailscale interface. |
| `extraSetFlags` | `listOf str` | `[ ]` | Additional flags appended to the hardened `tailscale set` defaults on boot/rebuild. |
| `extraUpFlags` | `listOf str` | `[ ]` | Additional command-line flags passed to `tailscale up` (only applied by NixOS when `services.tailscale.authKeyFile` is set). |
| `peerRules` | `listOf submodule` | `[ ]` | Source-IP-scoped firewall rules applied on the Tailscale interface. |
| `peerRules.*.sourceIP` | `str` | `None` | Tailscale peer IP or CIDR permitted by this rule. |
| `peerRules.*.tcpPorts` | `port` | `[ ]` | TCP ports allowed from this Tailscale peer. |
| `peerRules.*.udpPorts` | `port` | `[ ]` | UDP ports allowed from this Tailscale peer. |

