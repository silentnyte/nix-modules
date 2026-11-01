# nsNodeExporter Module

Prometheus Node Exporter host metrics collection service.

## Example Configuration

*File: `systems/<host>/configuration.nix`*

```nix
nsModules.nsNodeExporter = {
  enable = true;
  internalAllowedRanges = [ ];
  openFirewall = true;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `internalAllowedRanges` | `listOf str` | `[ "127.0.0.0/8" "::1/128" "172.16.0.0/12" ]` | Internal CIDR ranges permitted to access the Node Exporter port. |
| `openFirewall` | `bool` | `true` | Whether to allow internal access to Node Exporter in the firewall. |

