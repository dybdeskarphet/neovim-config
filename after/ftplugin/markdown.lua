if not vim.g._markdown_plugins_loaded then
	vim.g._markdown_plugins_loaded = true

	-- md-pdf.nvim {{{
	require("md-pdf").setup({
		pdf_engine = "typst",
		margins = "2cm",
		toc = true,
		pandoc_user_args = {
			"--metadata-file",
			vim.fn.stdpath("config") .. "/pandoc/typst.yaml",
			"--lua-filter",
			vim.fn.stdpath("config") .. "/pandoc/mermaid.lua",
		},
		preview_cmd = function()
			return "zathura"
		end,
	})
	-- }}}

	-- markdown-preview {{{
	require("markdown-preview").setup({
		theme = "dark",
		browser = { "brave", "--new-window" },
		preview_options = {
			sync_scroll_type = "top",
			front_matter = "panel",
		},
	})
	-- }}}

	-- easytables.nvim {{{
	require("easytables").setup()
	-- }}}

	-- Keybindings {{{
	local h = require("helpers")
	h.nm("<leader>mp", "<cmd>MarkdownPreview<CR>", "Preview markdown file")
	h.nm("<leader>mt", "<cmd>RenderMarkdown toggle<CR>", "Toggle markdown rendering")
	h.nm("<leader>mc", function()
		require("md-pdf").convert_md_to_pdf()
	end, "Convert markdown file to PDF")
	-- }}}
end

require("todo_lint").attach(vim.api.nvim_get_current_buf())

-- vim: fdm=marker fdl=0
