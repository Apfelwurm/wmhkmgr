{ config, lib, pkgs, ... }:

let
  cfg = config.services.wmhkmgr;
  toml = pkgs.formats.toml { };
  configFile = toml.generate "wmhkmgr.toml" cfg.settings;
in
{
  options.services.wmhkmgr = {
    enable = lib.mkEnableOption "wmhkmgr window shortcuts";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ./package.nix { };
      description = "The wmhkmgr package to use.";
    };

    settings = lib.mkOption {
      type = toml.type;
      default = { };
      description = "Contents of ~/.config/wmhkmgr/config.toml, see config.example.toml.";
      example = {
        apps.vscode = { class = "codium"; exec = "codium"; shortcut = "LOGO+v"; };
      };
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];
    xdg.configFile."wmhkmgr/config.toml".source = configFile;

    systemd.user.services.wmhkmgr = {
      Unit = {
        Description = "wmhkmgr global shortcuts";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
        X-Restart-Triggers = [ "${configFile}" ];
      };
      Service = {
        ExecStart = "${lib.getExe cfg.package} --daemon";
        Restart = "on-failure";
        RestartSec = 10;
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
