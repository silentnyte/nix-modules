# nsQuadletNix Module

Deploys and configures the nsQuadletNix module.

## Overview

This module is configured using `nsModules.nsQuadletNix` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
nsModules.nsQuadletNix = {
  enable = true;
};
```

