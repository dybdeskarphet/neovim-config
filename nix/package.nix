{
  pkgs,
  inputs,
  config ? { },
}:
let
  inherit (pkgs) lib vimPlugins vimUtils;
  system = pkgs.stdenv.hostPlatform.system;

  # Evaluate user options {{{
  evaluated = lib.evalModules {
    modules = [
      { options = import ./options.nix { inherit lib; }; }
      config
    ];
  };
  cfg = evaluated.config;
  anyAiEnabled = cfg.ai.agy.enable || cfg.ai.claudeCode.enable || cfg.ai.copilot.enable;
  # }}}

  # Generated assets {{{
  typstMetadata = pkgs.writeText "typst.yaml" ''
    toc: true
    toc-depth: 3
    lang: ${cfg.locale.pandocLang}
    papersize: ${cfg.locale.paperSize}
    mainfont: "${cfg.locale.mainFont}"
    margin:
      x: 2cm
      y: 2cm
  '';

  luaOpts = {
    browser = cfg.browser;
    pdf_viewer = cfg.pdfViewer;
    latex_compiler = cfg.latexCompiler;
    python_repl = cfg.pythonRepl.enable;
    ai = {
      agy = cfg.ai.agy.enable;
      claude_code = cfg.ai.claudeCode.enable;
      copilot = cfg.ai.copilot.enable;
    };
    nixd = {
      flake = cfg.nixd.flake;
      system = if cfg.nixd.system != null then cfg.nixd.system else system;
      hostname = if cfg.nixd.hostname != null then cfg.nixd.hostname else false;
      home_manager = cfg.nixd.homeManager.enable;
    };
    locale = {
      spelllang = cfg.locale.spelllang;
    };
    nerd_font = cfg.nerdFont.enable;
    ascii_header = cfg.asciiHeader;
    pandoc = {
      typst_metadata = "${typstMetadata}";
      mermaid_filter = "${./mermaid.lua}";
    };
  };
  # }}}

  # Config source {{{
  configDir = lib.fileset.toSource {
    root = ./..;
    fileset = lib.fileset.unions [
      ../init.lua
      ../plugin
      ../lsp
      ../after
      ../snippets
      ../spell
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
    vimPlugins.vimtex
    vimPlugins.csvview-nvim
    vimPlugins.live-preview-nvim
  ]
  ++ lib.optional anyAiEnabled vimPlugins.codecompanion-nvim
  ++ [
    # Not in nixpkgs (or different upstream fork)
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
  # }}}

  # Extra packages {{{
  extraPackages =
    (with pkgs; [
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
    ])
    ++ lib.optional cfg.pythonRepl.enable pkgs.uv;
  # }}}

  # Neovim wrapper {{{
  configPkg = pkgs.runCommand "nvim-user-config" { } ''
    cp -r ${configDir} $out
  '';
  # }}}
in
pkgs.wrapNeovimUnstable pkgs.neovim-unwrapped {
  inherit (cfg) viAlias vimAlias;
  plugins = plugins ++ [ configPkg ];
  wrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath extraPackages)
  ];
  luaRcContent = ''
    _G.Config = { opts = ${lib.generators.toLua { } luaOpts} }
    dofile("${configDir}/init.lua")
  '';
}

# vim: fdm=marker fdl=0
