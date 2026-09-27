# nsPodman Module

Deploys and configures the nsPodman module.

## Overview

This module is configured using `nsModules.nsPodman` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
nsModules.nsPodman = {
  enable = true;
  autoPrune = {
    dates = "03:00";
    enable = true;
  };
  enableBtrfs = false;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `autoPrune.dates` | `str` | `"03:00"` | Calendar schedule for when podman system prune runs. |
| `autoPrune.enable` | `bool` | `true` | Enable daily automated podman system prune garbage collection. |
| `enableBtrfs` | `bool` | `false` | Enable btrfs storage driver for rootless Podman. |

