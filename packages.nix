{ pkgs, inputs }:
let
  inherit (pkgs) vimPlugins vimUtils;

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
in
{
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
      (vimUtils.buildVimPlugin {
        name = "min.nvim";
        src = inputs.min-nvim;
      })
      (vimUtils.buildVimPlugin {
        name = "easytables.nvim";
        src = inputs.easytables-nvim;
      })
      (vimUtils.buildVimPlugin {
        name = "md-pdf.nvim";
        src = inputs.md-pdf-nvim;
      })
      (vimUtils.buildVimPlugin {
        name = "vim-mediawiki";
        src = inputs.vim-mediawiki;
        nvimSkipModules = [ "vim-mediawiki.cmp_mediawiki" ];
      })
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
}
