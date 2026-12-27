# nsNodeExporter Module

Prometheus Node Exporter host metrics collection service.

## Example Configuration

*File: `systems/<host>/configuration.nix`*

```nix
nsModules.nsNodeExporter = {
  enable = true;
  internalAllowedRanges = [ ];
  openFirewall = false;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `internalAllowedRanges` | `listOf str` | `[ ]` | Internal CIDR ranges permitted to access the Node Exporter port. Appends to the module's loopback and local container bridge base ranges; use `lib.mkForce` to replace them. |
| `openFirewall` | `bool` | `false` | Whether to open the Node Exporter port in the firewall for internalAllowedRanges. Disabled by default since rootless Podman containers (e.g. Alloy) scrape over host loopback (lo). |

