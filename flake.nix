{
  description = "Custom NixOS system-level modules";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    quadlet-nix = {
      url = "github:SEIAROTg/quadlet-nix";
    };
    nixos-vscode-server = {
      url = "github:nix-community/nixos-vscode-server";
    };
    impermanence = {
      url = "github:nix-community/impermanence";
    };
  };

  outputs = {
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
      "x86_64-darwin"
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

    # Formatter
    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);
  };
}
