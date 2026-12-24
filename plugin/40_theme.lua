-- Colorscheme (min.nvim) {{{
require("min").setup({
	flavor = "kanagawa",
	transparent = true,
	contrast = "low",
	theme = "dark",
	markdown_docstring = {
		python = true,
	},
})
vim.cmd.colorscheme("min")
-- }}}

-- vim: fdm=marker fdl=0
