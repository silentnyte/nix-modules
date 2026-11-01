# nsVscodeServer Module

VS Code Server and nix-ld support.

## Example Configuration

*File: `systems/<host>/configuration.nix`*

```nix
nsModules.nsVscodeServer = {
  enable = true;
};
```

