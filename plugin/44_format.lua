Config.later(function()
	-- conform.nvim {{{
	require("conform").setup({
		formatters_by_ft = {
			lua = { "stylua" },
			python = { "ruff_fix", "ruff_format" },
			rust = { "rustfmt" },
			html = { "prettierd", lsp_format = "fallback" },
			javascript = { "biome", lsp_format = "fallback" },
			typescript = { "biome", lsp_format = "fallback" },
			svelte = { "prettier", lsp_format = "fallback" },
			markdown = { "prettierd", lsp_format = "fallback" },
			typescriptreact = { "biome", lsp_format = "fallback" },
			javascriptreact = { "biome", lsp_format = "fallback" },
			sh = { "shfmt" },
			typst = { "typstyle", lsp_format = "fallback" },
			pkgbuild = { "shfmt" },
			PKGBUILD = { "shfmt" },
			nix = { "nixfmt", lsp_format = "fallback" },
			toml = { "taplo", lsp_format = "fallback" },
			fish = { lsp_format = "prefer" },
		},
		formatters = {
			shfmt = {
				prepend_args = { "-ln", "bash" },
			},
			ruff_fix = {
				append_args = { "--unfixable", "F401" },
			},
		},
		format_on_save = function(bufnr)
			if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
				return
			end
			return { timeout_ms = 2000, lsp_format = "fallback" }
		end,
	})
	-- }}}

	-- Commands {{{
	vim.api.nvim_create_user_command("FormatDisable", function(args)
		if args.bang then
			vim.b.disable_autoformat = true
			vim.notify("Disabled autoformat for current buffer")
		else
			vim.g.disable_autoformat = true
			vim.notify("Disabled autoformat globally")
		end
	end, {
		desc = "Disable autoformat-on-save",
		bang = true,
	})
	vim.api.nvim_create_user_command("FormatEnable", function(args)
		if args.bang then
			vim.b.disable_autoformat = false
			vim.notify("Enabled autoformat for current buffer")
		else
			vim.b.disable_autoformat = false
			vim.g.disable_autoformat = false
			vim.notify("Enabled autoformat globally")
		end
	end, {
		desc = "Re-enable autoformat-on-save",
		bang = true,
	})
	-- }}}

	-- Keybindings {{{
	Config.nm("<leader>lfe", "<cmd>FormatEnable!<cr>", "Enable formatting (buffer)")
	Config.nm("<leader>lfd", "<cmd>FormatDisable!<cr>", "Disable formatting (buffer)")
	Config.nm("<leader>F", function()
		require("conform").format({ bufnr = vim.api.nvim_get_current_buf() })
	end, "Format the buffer")
	-- }}}
end)

-- vim: fdm=marker fdl=0
