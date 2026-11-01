# nsDockerRootless Module

Rootless Docker daemon.

> [!NOTE]
> Unused module

## Example Configuration

*File: `systems/<host>/configuration.nix`*

```nix
nsModules.nsDockerRootless = {
  enable = true;
  package = "value";
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `package` | `package` | `<derivation docker-29.6.0>` | The Docker package to use for the rootless Docker daemon. |

