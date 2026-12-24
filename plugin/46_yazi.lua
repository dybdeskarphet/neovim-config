Config.later(function()
	-- yazi.nvim {{{
	require("yazi").setup({
		floating_window_scaling_factor = 0.85,
		floating_window_opts = {
			border = "rounded",
		},
	})
	-- }}}

	-- Keybindings {{{
	vim.keymap.set("n", "T", function()
		require("yazi").yazi()
	end)
	-- }}}
end)

-- vim: fdm=marker fdl=0
