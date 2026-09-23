# nsPodman Module

Deploys and configures the nsPodman module.

## Overview

This module is configured using `nsModules.nsPodman` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
nsModules.nsPodman = {
  enable = true;
  enableBtrfs = false;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `enableBtrfs` | `bool` | `false` | Enable support for Btrfs storage driver in Podman (adds btrfs-progs). |

