# > [!NOTE]
# > Unused module
{
  lib,
  config,
  ...
}:
with lib; let
  cfg = config.nsModules.nsQuadletNix;
in {
  options.nsModules.nsQuadletNix = {
    enable = mkEnableOption "Quadlet Nix system-level service generation for NixOS";
  };

  config = mkIf cfg.enable {
    virtualisation.quadlet = {
      enable = true;
      autoEscape = true;
    };
  };
}
