{self}: {
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.nomm;
  system = pkgs.stdenv.hostPlatform.system;
in {
  options.programs.nomm = {
    enable = lib.mkEnableOption "Nuclear Option Mod Manager";
    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${system}.default;
      defaultText = lib.literalExpression "nomm.packages.${pkgs.stdenv.hostPlatform.system}.default";
      description = "The NOMM package to use.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [cfg.package];

    xdg.mime.defaultApplications = {
      "application/x-nomm-modpack" = "nomm.desktop";
    };
  };
}
