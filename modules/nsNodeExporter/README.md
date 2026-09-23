# nsNodeExporter Module

Deploys and configures the nsNodeExporter module.

## Overview

This module is configured using `nsModules.nsNodeExporter` in your host's configurations.

## Example Hub-Side Configuration (`systems/<host>/configuration.nix`)

Add the following code snippet to your machine's configuration to enable and configure the module:

```nix
nsModules.nsNodeExporter = {
  enable = true;
};
```

