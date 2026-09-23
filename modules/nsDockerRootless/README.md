# nsDockerRootless Module

Deploys and configures the nsDockerRootless module.

## Overview

This module is configured using `nsModules.nsDockerRootless` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
nsModules.nsDockerRootless = {
  enable = true;
};
```

