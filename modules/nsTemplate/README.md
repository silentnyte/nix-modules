# nsTemplate Module

Deploys and configures the nsTemplate module.

## Additional Instructions & Links

nix-system-modules/ns<Name>/default.nix

## Overview

This module is configured using `nsModules.nsTemplate` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
nsModules.nsTemplate = {
  enable = true;
  port = 8080;
};
```

## Configuration Options

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `port` | `port` | `8080` | Port the service listens on. |

