# nsPodman Module

Rootless Podman engine.

## Example Configuration

*File: `systems/<host>/configuration.nix`*

```nix
nsModules.nsPodman = {
  enable = true;
  autoPrune = "value";
  enableQuadlet = false;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `autoPrune` | `null or one of "daily", "weekly"` | `null` | Schedule for periodically pruning unused system-level Podman resources, or null to disable. |
| `enableQuadlet` | `bool` | `false` | Enable Quadlet Nix system-level service generation for rootful containers. |

