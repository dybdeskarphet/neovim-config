{
  description = "Standalone Nix-wrapped Neovim 0.13 configuration";

  # Inputs {{{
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
  # }}}

  outputs =
    {
      self,
      nixpkgs,
      ...
    }@inputs:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;

      # Package builder {{{
      mkNeovim =
        {
          pkgs,
          config ? { },
          ...
        }@args:
        let
          extraOpts = builtins.removeAttrs args [
            "pkgs"
            "config"
          ];
          userConfig = if args ? config then config else extraOpts;
        in
        import ./nix/package.nix {
          inherit pkgs inputs;
          config = userConfig;
        };

      mkDefaultPackage =
        pkgs:
        pkgs.lib.makeOverridable (
          userConfig:
          import ./nix/package.nix {
            inherit pkgs inputs;
            config = userConfig;
          }
        ) { };
      # }}}
    in
    {
      # Library {{{
      lib = {
        inherit mkNeovim;
      };
      # }}}

      # Packages {{{
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          nvim = mkDefaultPackage pkgs;
        in
        {
          default = nvim;
          neovim = nvim;
        }
      );
      # }}}

      # Apps {{{
      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = nixpkgs.lib.getExe self.packages.${system}.default;
          meta = {
            description = "Standalone Nix-wrapped Neovim 0.13 configuration";
          };
        };
      });
      # }}}

      # Modules {{{
      nixosModules.default = import ./nix/module.nix {
        inherit inputs;
        target = "nixos";
      };

      homeManagerModules.default = import ./nix/module.nix {
        inherit inputs;
        target = "home-manager";
      };
      # }}}
    };
}

# vim: fdm=marker fdl=0
