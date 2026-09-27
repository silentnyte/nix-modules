# nsBtrbkSnapshots Module

Deploys and configures the nsBtrbkSnapshots module.

## Overview

This module is configured using `nsModules.nsBtrbkSnapshots` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
nsModules.nsBtrbkSnapshots = {
  enable = true;
};
```

