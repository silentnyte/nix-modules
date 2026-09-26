# nsBluetooth Module

Deploys and configures the nsBluetooth module.

## Overview

This module is configured using `nsModules.nsBluetooth` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
nsModules.nsBluetooth = {
  enable = true;
  powerOnBoot = true;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `powerOnBoot` | `bool` | `true` | Whether to power up the default Bluetooth controller on boot. |

