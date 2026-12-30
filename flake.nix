{
  description = "Custom NixOS system-level modules";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    quadlet-nix = {
      url = "github:SEIAROTg/quadlet-nix";
    };
    nixos-vscode-server = {
      url = "github:nix-community/nixos-vscode-server";
      inputs.flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    impermanence = {
      url = "github:nix-community/impermanence";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "";
    };
  };

  outputs = {
    self,
    nixpkgs,
    disko,
    impermanence,
    quadlet-nix,
    nixos-vscode-server,
    ...
  }: let
    forAllSystems = nixpkgs.lib.genAttrs [
      "aarch64-linux"
      "i686-linux"
      "x86_64-linux"
      "aarch64-darwin"
    ];
  in {
    nixosModules.default = {
      imports = [
        disko.nixosModules.disko
        impermanence.nixosModules.impermanence
        quadlet-nix.nixosModules.quadlet
        nixos-vscode-server.nixosModules.default
        ./modules/default.nix
      ];
    };

    nixosConfigurations.ci = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        self.nixosModules.default
        ./modules/nsTemplate
        ./tests/ci.nix
        {nsModules.nsTemplate.enable = true;}
      ];
    };

    checks.x86_64-linux = {
      ci-eval = self.nixosConfigurations.ci.config.system.build.toplevel;
    };

    # Formatter
    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);
  };
}
