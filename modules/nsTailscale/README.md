# nsTailscale Module

Tailscale mesh networking daemon.

## Example Configuration

*File: `systems/<host>/configuration.nix`*

```nix
nsModules.nsTailscale = {
  enable = true;
  allowedTCPPorts = [ ];
  extraUpFlags = [ ];
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `allowedTCPPorts` | `port` | `[ ]` | List of TCP ports to allow on the Tailscale interface. |
| `extraUpFlags` | `listOf str` | `[ ]` | Additional command-line flags to pass to the tailscale up command. |

