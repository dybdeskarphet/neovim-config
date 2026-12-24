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
    markdown-preview-nvim = {
      url = "github:sammaji/markdown-preview.nvim";
      flake = false;
    };
    vim-mediawiki = {
      url = "github:m-pilia/vim-mediawiki";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      min-nvim,
      easytables-nvim,
      md-pdf-nvim,
      markdown-preview-nvim,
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
            (
              let
                mkdpBinInfo =
                  {
                    x86_64-linux = {
                      name = "markdown-preview-linux";
                      hash = "sha256-hZeeHa3VHbUaXGZvavmo2RIOmMGvML1/1P8RgG94Y2Q=";
                    };
                    aarch64-linux = {
                      name = "markdown-preview-linux-arm64";
                      hash = "sha256-OwvIvto+GZeRR64nFNETpyD8onpth+QN8k+XNFZ+br0=";
                    };
                  }
                  .${system};
                mkdpBinTar = pkgs.fetchurl {
                  url = "https://github.com/sammaji/markdown-preview.nvim/releases/download/v0.3.1/${mkdpBinInfo.name}.tar.gz";
                  inherit (mkdpBinInfo) hash;
                };
              in
              vimUtils.buildVimPlugin {
                name = "markdown-preview.nvim";
                src = markdown-preview-nvim;
                nvimRequireCheck = "markdown-preview";
                postInstall = ''
                  mkdir -p "$out/app/bin"
                  tar -xzf "${mkdpBinTar}" -C "$out/app/bin"
                  chmod +x "$out/app/bin/${mkdpBinInfo.name}"
                '';
              }
            )
          ];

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
          ];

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
              dofile("${configDir}/init.lua")
            '';
          };
        in
        {
          default = nvim;
          neovim = nvim;
        }
      );

      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/nvim";
        };
      });
    };
}
