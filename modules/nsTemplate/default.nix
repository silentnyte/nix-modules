# nix-system-modules/ns<Name>/default.nix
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
    enable = mkEnableOption "<Short description of system feature>";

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
