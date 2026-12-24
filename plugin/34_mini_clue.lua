Config.later(function()
	local clue = require("mini.clue")
	local clues = {
		{ mode = "n", keys = "<leader>m", desc = "+Markdown" },
		{ mode = "n", keys = "<leader>S", desc = "+Spellcheck" },
		{ mode = "n", keys = "<leader>t", desc = "+Pick" },
		{ mode = "n", keys = "<leader>k", desc = "+REPL" },
		{ mode = "n", keys = "<leader>tg", desc = "+Git Pick" },
		{ mode = "n", keys = "<leader>l", desc = "+LSP commands" },
		clue.gen_clues.square_brackets(),
		clue.gen_clues.builtin_completion(),
		clue.gen_clues.g(),
		clue.gen_clues.marks(),
		clue.gen_clues.registers(),
		clue.gen_clues.windows(),
		clue.gen_clues.z(),
	}
	if Config.ai_enabled() then
		table.insert(clues, { mode = "n", keys = "<leader>a", desc = "+AI" })
		table.insert(clues, { mode = "x", keys = "<leader>a", desc = "+AI" })
	end

	clue.setup({
		-- Triggers {{{
		triggers = {
			{ mode = { "n", "x" }, keys = "<Leader>" },
			{ mode = "n", keys = "[" },
			{ mode = "n", keys = "]" },
			{ mode = "i", keys = "<C-x>" },
			{ mode = { "n", "x" }, keys = "g" },
			{ mode = { "n", "x" }, keys = "'" },
			{ mode = { "n", "x" }, keys = "`" },
			{ mode = { "n", "x" }, keys = '"' },
			{ mode = { "i", "c" }, keys = "<C-r>" },
			{ mode = "n", keys = "<C-w>" },
			{ mode = { "n", "x" }, keys = "z" },
		},
		-- }}}

		-- Clues {{{
		clues = clues,
		-- }}}

		-- Window {{{
		window = {
			delay = 100,
		},
		-- }}}
	})
end)

-- vim: fdm=marker fdl=0
