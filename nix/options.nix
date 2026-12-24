{ lib }:
let
  inherit (lib) mkEnableOption mkOption types;

  defaultAsciiHeader = lib.concatStringsSep "\n" [
    "                            ▄"
    "    █     ▄▄█   ▄▀█▄       ▄▀              ▄█"
    "█   █  ▄▄▀  ▀  █▀ █ ▀▄ █   █   ▀█▀▀   █▄  ▄▀█"
    "█▀▄  █   █▀  █ █     █  █ ▄▀    █     █ ▀█  █"
    "▀  ▀▄█ ▄█▄▄▀▀▀  ▀▄▄▄▀    ▀█   ▄▄█▀▀▀▀  █   █"
    "     ▀                    ▀            ▀"
  ];
in
{
  viAlias = mkOption {
    type = types.bool;
    default = false;
    description = "Symlink `vi` to the wrapped `nvim` binary.";
  };

  vimAlias = mkOption {
    type = types.bool;
    default = false;
    description = "Symlink `vim` to the wrapped `nvim` binary.";
  };

  browser = mkOption {
    type = types.str;
    default = "brave --new-window";
    description = ''
      Browser command used by live-preview.nvim.
      Set to "default" to use the system default browser via vim.ui.open.
    '';
  };

  pdfViewer = mkOption {
    type = types.str;
    default = "zathura";
    description = "PDF viewer command used by md-pdf.nvim and vimtex.";
  };

  latexCompiler = mkOption {
    type = types.str;
    default = "latexrun";
    description = "LaTeX compiler method used by vimtex.";
  };

  pythonRepl = {
    enable = mkEnableOption "Python REPL in iron.nvim (also adds uv to PATH)" // {
      default = true;
    };
  };

  ai = {
    agy.enable = mkEnableOption "Antigravity ACP adapter in codecompanion.nvim" // {
      default = true;
    };
    claudeCode.enable = mkEnableOption "Claude Code ACP adapter in codecompanion.nvim" // {
      default = true;
    };
    copilot.enable = mkEnableOption "GitHub Copilot HTTP adapter in codecompanion.nvim" // {
      default = true;
    };
  };

  nixd = {
    flake = mkOption {
      type = types.str;
      default = "(builtins.getFlake (toString ./.))";
      description = "Nix expression referencing the flake used by nixd.";
    };
    system = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = ''
        System name for nixd nixpkgs evaluation.
        Defaults to the target package system (e.g. "x86_64-linux").
      '';
    };
    hostname = mkOption {
      type = types.nullOr types.str;
      default = "nixos";
      description = ''
        NixOS configuration attribute name under nixosConfigurations for nixd option completion.
        Set to null to disable NixOS and Home Manager option expressions.
      '';
    };
    homeManager.enable = mkEnableOption "Home Manager option completion in nixd" // {
      default = true;
    };
  };

  locale = {
    spelllang = mkOption {
      type = types.str;
      default = "tr";
      description = "Default Neovim spellcheck language (vim.opt.spelllang).";
    };
    pandocLang = mkOption {
      type = types.str;
      default = "tr-TR";
      description = "BCP-47 language tag passed to Pandoc/Typst PDF export.";
    };
    paperSize = mkOption {
      type = types.str;
      default = "a4";
      description = "Paper size passed to Pandoc/Typst PDF export.";
    };
    mainFont = mkOption {
      type = types.str;
      default = "Libertinus Serif";
      description = "Main font passed to Pandoc/Typst PDF export.";
    };
  };

  nerdFont = {
    enable = mkEnableOption "Nerd Font glyphs across UI, signs, completion, and markdown" // {
      default = true;
    };
  };

  asciiHeader = mkOption {
    type = types.str;
    default = defaultAsciiHeader;
    description = "ASCII art header displayed by mini.starter.";
  };
}
