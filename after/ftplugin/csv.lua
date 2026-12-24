if not vim.g._csv_plugins_loaded then
	vim.g._csv_plugins_loaded = true

	-- Initialize plugins {{{
	add({ gh("hat0uma/csvview.nvim") })
	-- }}}

	-- csvview.nvim {{{
	require("csvview").setup({
		view = {
			---@type "highlight" | "border"
			display_mode = "highlight",
		},
	})
	-- }}}
end

-- vim: fdm=marker fdl=0
