# nsPodman Module

Rootless Podman engine.

## Example Configuration

*File: `systems/<host>/configuration.nix`*

```nix
nsModules.nsPodman = {
  enable = true;
  enableBtrfs = false;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `enableBtrfs` | `bool` | `false` | Enable btrfs storage driver for rootless Podman. |

