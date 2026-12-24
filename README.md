<p align="center">
    <img height="100" src='./assets/logo.png'/>
</p>

<p align="center">
This is my personal Neovim configuration (targeting Neovim 0.13.0), designed to be managed declaratively with Nix. It includes plugins, native LSP configs, formatting, and markdown/REPL tooling.
</p>

## Screenshots

<img src="assets/initial.png"/>
<img src="assets/code.png"/>

## Installation

This configuration expects plugins, Tree-sitter parsers, language servers, and formatters to be provided externally via Nix (no `vim.pack`, `mason.nvim`, or `nvim-treesitter` installer).

Point Neovim's config path at this directory and supply the required packages on `PATH` and in Neovim's runtimepath.

## Configuration Structure

- `init.lua` – Defines the shared `_G.Config` helper table.
- `plugin/` – Small, single-purpose files ordered by numeric prefix (`1x` core/ui2, `2x` keymaps, `3x` mini.nvim, `4x` external plugins).
- `lsp/` – Native `vim.lsp.config` server definitions.
- `after/ftplugin/` – Filetype-specific settings and plugin setup.
- `nix/` – Configurable Nix options, package builder, NixOS/Home Manager modules, and Mermaid Pandoc filter.
- `snippets/` – User-defined snippets.
- `spell/` – Spell files.
