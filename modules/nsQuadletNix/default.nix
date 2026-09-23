{
  lib,
  config,
  ...
}:
with lib; let
  cfg = config.nsModules.nsQuadletNix;
in {
  options.nsModules.nsQuadletNix = {
    enable = options.mkEnableOption "NixOS Quadlet Nix";
  };

  config = mkIf cfg.enable {
    virtualisation.quadlet = {
      enable = true;
      autoEscape = true;
    };
  };
}
