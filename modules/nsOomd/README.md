# nsOomd Module

Deploys and configures the nsOomd module.

## Additional Instructions & Links

nix-system-modules/modules/nsOomd/default.nix

## Overview

This module is configured using `nsModules.nsOomd` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
nsModules.nsOomd = {
  enable = true;
  memoryPressureDurationSec = "20s";
  nixDaemonOOMScoreAdjust = 350;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `memoryPressureDurationSec` | `str` | `"20s"` | Default memory pressure duration before systemd-oomd takes action. |
| `nixDaemonOOMScoreAdjust` | `signed integer` | `350` | OOMScoreAdjust for nix-daemon.service (higher value makes it killed first under memory pressure). |

