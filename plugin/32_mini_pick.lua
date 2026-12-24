Config.later(function()
	require("mini.pick").setup({
		window = {
			config = nil,
			prompt_caret = "▏",
			prompt_prefix = " ",
		},
		mappings = {
			send_to_qflist = {
				char = "<C-q>",
				func = function()
					vim.api.nvim_input("<C-a><M-CR>")
				end,
			},
		},
	})

	Config.nm("<leader>b", function()
		MiniPick.builtin.buffers()
	end, "Buffers")
	Config.nm("<leader>tgb", function()
		MiniExtra.pickers.git_branches()
	end, "Git branches")
	Config.nm("<leader>tgo", function()
		MiniExtra.pickers.git_files()
	end, "Git files")
	Config.nm("<leader>to", function()
		MiniPick.builtin.files()
	end, "Smart find files")
	Config.nm("<leader>f", function()
		MiniPick.builtin.files()
	end, "Smart find files")
	Config.nm("<leader>tx", function()
		MiniExtra.pickers.diagnostic()
	end, "Search diagnostics")
	Config.nm("<leader>tt", function()
		MiniPick.builtin.grep_live()
	end, "Live grep")
	Config.nm("<leader>ty", function()
		MiniExtra.pickers.hipatterns()
	end, "Find to-do marks")
end)
