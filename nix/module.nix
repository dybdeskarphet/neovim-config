{
  inputs,
  target,
}:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.neovim-config;
  optionDefs = import ./options.nix { inherit lib; };
  optionNames = builtins.attrNames optionDefs;
  userConfig = lib.filterAttrs (name: _: builtins.elem name optionNames) cfg;
in
{
  options.programs.neovim-config = optionDefs // {
    enable = lib.mkEnableOption "custom Neovim configuration";
    package = lib.mkOption {
      type = lib.types.package;
      readOnly = true;
      default = import ./package.nix {
        inherit pkgs inputs;
        config = userConfig;
      };
      description = "The wrapped Neovim package configured with these options.";
    };
  };

  config = lib.mkIf cfg.enable (
    if target == "home-manager" then
      {
        home.packages = [ cfg.package ];
      }
    else
      {
        environment.systemPackages = [ cfg.package ];
      }
  );
}
