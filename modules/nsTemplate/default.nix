{
  config,
  lib,
  ...
}:
with lib; let
  cfg = config.nsModules.nsTemplate;
in {
  imports = [
    # Add imports here. Example:
    # ./modules/foo.nix
    # ./modules/bar.nix
  ];

  options.nsModules.nsTemplate = {
    # Provide a clear, meaningful description of the module (used in generated docs)
    enable = mkEnableOption "Clear, meaningful description of this system service or feature";

    # Add typed options here. Example:
    # port = mkOption {
    #   type = types.port;
    #   default = 8080;
    #   description = "Port the service listens on.";
    # };
  };

  config = mkIf cfg.enable {
    # NixOS settings: services.*, programs.*, virtualisation.*, networking.*, etc.
    # Do NOT add virtualisation.quadlet.* here — that belongs in nix-quadlet-stacks.
  };
}
