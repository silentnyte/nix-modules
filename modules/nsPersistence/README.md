# nsPersistence Module

Universal Quadlet and system impermanence mapping.

## Example Configuration

*File: `systems/<host>/configuration.nix`*

```nix
nsModules.nsPersistence = {
  enable = true;
  enableImpermanence = true;
  extraDirectories = [ ];
  extraFiles = [ ];
  quadletUsers = [ ];
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `enableImpermanence` | `bool` | `true` | Enable NixOS impermanence for system files and user home directories. |
| `extraDirectories` | `listOf str` | `[ ]` | Extra system directories to persist under impermanence. |
| `extraFiles` | `listOf str` | `[ ]` | Extra system files to persist under impermanence. |
| `quadletUsers` | `listOf str` | `[ "vops" ]` | Users with Quadlet/container stacks enabled who require stack directory persistence and bind-mounts. |

