Config.later(function()
	-- Servers {{{
	vim.lsp.enable({
		"lua_ls",
		"fish_lsp",
		"tailwindcss",
		"basedpyright",
		"rust_analyzer",
		"marksman",
		"jsonls",
		"ts_ls",
		"cssls",
		"bashls",
		"texlab",
		"hyprls",
		"yamlls",
		"taplo",
		"tinymist",
		"svelte",
		"nixd",
	})
	-- }}}

	-- Document colors {{{
	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("LspDocumentColors", { clear = true }),
		callback = function(args)
			local client = vim.lsp.get_client_by_id(args.data.client_id)
			if client and client:supports_method("textDocument/documentColor") then
				vim.lsp.document_color.enable(true, { bufnr = args.buf })
			end
		end,
	})
	-- }}}

	-- Keybindings {{{
	local lsp = vim.lsp
	Config.nm("<leader>x", function()
		MiniExtra.pickers.diagnostic()
	end, "Diagnostics picker")
	Config.nm("<leader>X", vim.diagnostic.setloclist, "Diagnostics loclist")
	Config.nm("<leader>lh", function()
		local filter = { bufnr = 0 }
		lsp.inlay_hint.enable(not lsp.inlay_hint.is_enabled(filter), filter)
	end, "Toggle inlay hints")
	Config.nm("<leader>d", function()
		vim.diagnostic.open_float(nil, { focusable = true })
	end, "Diagnostics float")
	Config.nm("<leader>la", function()
		lsp.buf.code_action()
	end, "Code action")
	Config.nm("<leader>ln", function()
		lsp.buf.rename()
	end, "Rename symbol")
	Config.nm("<leader>lr", function()
		MiniExtra.pickers.lsp({ scope = "references" })
	end, "List references")
	Config.nm("gd", function()
		lsp.buf.definition()
	end, "Go to definition")
	Config.nm("gD", function()
		lsp.buf.declaration()
	end, "Go to Declaration")
	Config.nm("<leader>lR", "<cmd>lsp restart<cr>", "Restart LSP")
	Config.nm("<leader>li", "<cmd>checkhealth vim.lsp<cr>", "Get LSP info")
	Config.nm("<leader>lp", "<cmd>lsp stop<cr>", "Stop LSP")
	Config.nm("<leader>ls", "<cmd>lsp start<cr>", "Start LSP")
	-- }}}
end)

-- vim: fdm=marker fdl=0
