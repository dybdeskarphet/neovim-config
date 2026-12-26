{
  description = "Standalone Nix-wrapped Neovim 0.13 configuration";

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

  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;

      mkNeovim =
        pkgs:
        let
          inherit (pkgs) lib vimPlugins vimUtils;

          mkPlugin =
            name: extra:
            vimUtils.buildVimPlugin (
              {
                inherit name;
                src = inputs.${lib.replaceStrings [ "." ] [ "-" ] name};
              }
              // extra
            );

          configPkg =
            pkgs.runCommand "nvim-user-config"
              {
                src = lib.fileset.toSource {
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
              }
              ''
                cp -r $src $out
              '';

          treesitter = vimPlugins.nvim-treesitter.withPlugins (
            p: with p; [
              lua
              toml
              typescript
              javascript
              python
              rust
              hyprlang
              latex
              markdown
              markdown_inline
              csv
              html
              htmldjango
              nix
              tsx
              sql
              c_sharp
              corn
              yaml
            ]
          );

          plugins =
            (with vimPlugins; [
              mini-nvim
              blink-cmp
              blink-cmp-env
              friendly-snippets
              treesitter
              nvim-treesitter-context
              nvim-ts-autotag
              nvim-lspconfig
              conform-nvim
              render-markdown-nvim
              plenary-nvim
              yazi-nvim
              iron-nvim
              codecompanion-nvim
              vimtex
              csvview-nvim
              live-preview-nvim
            ])
            ++ [
              (mkPlugin "min.nvim" { })
              (mkPlugin "easytables.nvim" { })
              (mkPlugin "md-pdf.nvim" { })
              (mkPlugin "vim-mediawiki" { nvimSkipModules = [ "vim-mediawiki.cmp_mediawiki" ]; })
              configPkg
            ];

          extraPackages = with pkgs; [
            # LSP servers
            lua-language-server
            fish-lsp
            tailwindcss-language-server
            basedpyright
            rust-analyzer
            marksman
            vscode-langservers-extracted
            typescript-language-server
            bash-language-server
            texlab
            hyprls
            yaml-language-server
            taplo
            tinymist
            svelte-language-server
            nixd

            # Formatters
            typstyle
            biome
            prettierd
            prettier
            stylua
            ruff
            rustfmt
            shfmt
            nixfmt

            # Runtime tools
            pandoc
            typst
            mermaid-cli
            sqlite
            luajit
            ripgrep
            fd
            yazi
            uv
          ];
        in
        pkgs.wrapNeovimUnstable pkgs.neovim-unwrapped {
          inherit plugins;
          wrapperArgs = [
            "--prefix"
            "PATH"
            ":"
            (lib.makeBinPath extraPackages)
          ];
          luaRcContent = ''dofile("${configPkg}/init.lua")'';
        };
    in
    {
      packages = forAllSystems (
        system:
        let
          nvim = mkNeovim nixpkgs.legacyPackages.${system};
        in
        {
          default = nvim;
          neovim = nvim;
        }
      );

      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = nixpkgs.lib.getExe self.packages.${system}.default;
          meta.description = "Standalone Nix-wrapped Neovim 0.13 configuration";
        };
      });
    };
}
