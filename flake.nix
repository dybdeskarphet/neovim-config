{
  description = "Neovim 0.13 config and Home Manager plugins/packages module";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    min-nvim = {
      url = "github:dybdeskarphet/min.nvim";
      flake = false;
    };
    easytables-nvim = {
      url = "github:Myzel394/easytables.nvim";
      flake = false;
    };
    md-pdf-nvim = {
      url = "github:arminveres/md-pdf.nvim";
      flake = false;
    };
    vim-mediawiki = {
      url = "github:m-pilia/vim-mediawiki";
      flake = false;
    };
  };

  outputs = inputs: {
    homeManagerModules.default =
      { pkgs, ... }:
      let
        inherit (pkgs) lib;
        neovimPackages = import ./packages.nix { inherit pkgs inputs; };

        configDir = lib.fileset.toSource {
          root = ./.;
          fileset = lib.fileset.unions [
            ./init.lua
            ./plugin
            ./lsp
            ./after
            ./pandoc
            ./snippets
            ./spell
          ];
        };
      in
      {
        xdg.configFile."nvim" = {
          source = configDir;
          recursive = true;
        };

        programs.neovim = {
          inherit (neovimPackages) plugins extraPackages;
        };
      };
  };
}
