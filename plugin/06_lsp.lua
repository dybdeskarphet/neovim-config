local h = require("helpers")

h.later(function()
	-- Enable LSP servers {{{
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
		"csharp_ls",
		"taplo",
		"tinymist",
		"svelte",
		"nixd",
	})
	-- }}}

	-- Document colors on LspAttach {{{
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

	-- Mappings {{{
	local lsp = vim.lsp

	h.nm("<leader>x", function()
		MiniExtra.pickers.diagnostic()
	end, "Diagnostics picker")
	h.nm("<leader>X", vim.diagnostic.setloclist, "Diagnostics loclist")

	h.nm("<leader>lh", function()
		local filter = { bufnr = 0 }
		lsp.inlay_hint.enable(not lsp.inlay_hint.is_enabled(filter), filter)
	end, "Toggle inlay hints")

	h.nm("<leader>d", function()
		vim.diagnostic.open_float(nil, { focusable = true })
	end, "Diagnostics float")

	h.nm("<leader>la", function()
		lsp.buf.code_action()
	end, "Code action")

	h.nm("<leader>ln", function()
		lsp.buf.rename()
	end, "Rename symbol")

	h.nm("<leader>lr", function()
		MiniExtra.pickers.lsp({ scope = "references" })
	end, "List references")

	h.nm("gd", function()
		lsp.buf.definition()
	end, "Go to definition")

	h.nm("gD", function()
		lsp.buf.declaration()
	end, "Go to Declaration")

	h.nm("<leader>lR", "<cmd>lsp restart<cr>", "Restart LSP")
	h.nm("<leader>li", "<cmd>checkhealth vim.lsp<cr>", "Get LSP info")
	h.nm("<leader>lp", "<cmd>lsp stop<cr>", "Stop LSP")
	h.nm("<leader>ls", "<cmd>lsp start<cr>", "Start LSP")
	-- }}}

	-- Show code actions bulb {{{
	require("nvim-lightbulb").setup({
		autocmd = { enabled = true },
		sign = { enabled = false, text = "" },
		virtual_text = { enabled = true, text = "" },
	})
	-- }}}
end)

-- vim: fdm=marker fdl=0
