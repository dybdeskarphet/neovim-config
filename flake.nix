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
      min-nvim,
      easytables-nvim,
      md-pdf-nvim,
      vim-mediawiki,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          inherit (pkgs) lib vimPlugins vimUtils;

          # Config source {{{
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
          # }}}

          # Treesitter grammars {{{
          treesitter = vimPlugins.nvim-treesitter.withPlugins (p: [
            p.lua
            p.toml
            p.typescript
            p.javascript
            p.python
            p.rust
            p.hyprlang
            p.latex
            p.markdown
            p.markdown_inline
            p.csv
            p.html
            p.htmldjango
            p.nix
            p.tsx
            p.sql
            p.c_sharp
            p.corn
            p.yaml
          ]);
          # }}}

          # Plugins {{{
          plugins = [
            # From nixpkgs
            vimPlugins.mini-nvim
            vimPlugins.blink-cmp
            vimPlugins.blink-cmp-env
            vimPlugins.friendly-snippets
            treesitter
            vimPlugins.nvim-treesitter-context
            vimPlugins.nvim-ts-autotag
            vimPlugins.nvim-lspconfig
            vimPlugins.conform-nvim
            vimPlugins.render-markdown-nvim
            vimPlugins.plenary-nvim
            vimPlugins.yazi-nvim
            vimPlugins.iron-nvim
            vimPlugins.codecompanion-nvim
            vimPlugins.vimtex
            vimPlugins.csvview-nvim
            vimPlugins.live-preview-nvim

            # Not in nixpkgs (or different upstream fork)
            (vimUtils.buildVimPlugin {
              name = "min.nvim";
              src = min-nvim;
            })
            (vimUtils.buildVimPlugin {
              name = "easytables.nvim";
              src = easytables-nvim;
            })
            (vimUtils.buildVimPlugin {
              name = "md-pdf.nvim";
              src = md-pdf-nvim;
            })
            (vimUtils.buildVimPlugin {
              name = "vim-mediawiki";
              src = vim-mediawiki;
              nvimSkipModules = [ "vim-mediawiki.cmp_mediawiki" ];
            })
          ];
          # }}}

          # Extra packages {{{
          extraPackages = with pkgs; [
            # LSP servers
            lua-language-server
            fish-lsp
            tailwindcss-language-server
            basedpyright
            rust-analyzer
            marksman
            vscode-langservers-extracted # jsonls, cssls, html
            typescript-language-server
            bash-language-server
            texlab
            hyprls
            yaml-language-server
            taplo
            tinymist
            svelte-language-server
            nixd

            # Formatters / linters
            typstyle
            biome
            prettierd
            prettier
            stylua
            ruff
            rustfmt
            shfmt
            nixfmt

            # Runtime tools referenced by config/plugins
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
          # }}}

          # Neovim wrapper {{{
          configPkg = pkgs.runCommand "nvim-user-config" { } ''
            cp -r ${configDir} $out
          '';

          nvim = pkgs.wrapNeovimUnstable pkgs.neovim-unwrapped {
            plugins = plugins ++ [ configPkg ];
            wrapperArgs = [
              "--prefix"
              "PATH"
              ":"
              (lib.makeBinPath extraPackages)
            ];
            luaRcContent = ''
              dofile("${configPkg}/init.lua")
            '';
          };
          # }}}
        in
        {
          default = nvim;
          neovim = nvim;
        }
      );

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
    };
}

# vim: fdm=marker fdl=0
