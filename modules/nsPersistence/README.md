# nsPersistence Module

Deploys and configures the nsPersistence module.

## Overview

This module is configured using `nsModules.nsPersistence` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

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
| `quadletUsers` | `listOf str` | `[ ]` | Users with hmQuadletNix enabled who require stack directory persistence and bind-mounts. |

