-- mini.notify {{{
require("mini.notify").setup({
	lsp_progress = {
		enable = true,
	},
})
vim.notify = MiniNotify.make_notify({
	ERROR = { duration = 5000, hl_group = "DiagnosticError" },
	WARN = { duration = 5000, hl_group = "DiagnosticWarn" },
	INFO = { duration = 5000, hl_group = "MiniNotifyNormal" },
	DEBUG = { duration = 0, hl_group = "DiagnosticHint" },
	TRACE = { duration = 0, hl_group = "MiniNotifyNormal" },
	OFF = { duration = 0, hl_group = "MiniNotifyNormal" },
})
-- }}}

-- mini.starter {{{
local starter = require("mini.starter")
starter.setup({
	autoopen = true,
	evaluate_single = true,
	items = {
		starter.sections.builtin_actions(),
		starter.sections.recent_files(10, true, true),
	},

	header = [[                            ▄
    █     ▄▄█   ▄▀█▄       ▄▀              ▄█
█   █  ▄▄▀  ▀  █▀ █ ▀▄ █   █   ▀█▀▀   █▄  ▄▀█
█▀▄  █   █▀  █ █     █  █ ▄▀    █     █ ▀█  █
▀  ▀▄█ ▄█▄▄▀▀▀  ▀▄▄▄▀    ▀█   ▄▄█▀▀▀▀  █   █
     ▀                    ▀            ▀]],
	footer = [[]],
	content_hooks = {
		starter.gen_hook.indexing("all", { "Builtin actions" }),
		starter.gen_hook.aligning("center", "center"),
	},
	query_updaters = "abcdefghijklmnopqrstuvwxyz0123456789_-.",
	silent = true,
})
-- }}}

-- mini.tabline {{{
require("mini.tabline").setup({
	show_icons = true,
	format = function(buf_id, label)
		local suffix = vim.bo[buf_id].modified and " " or " "
		local prefix = buf_id == vim.api.nvim_get_current_buf() and "▎" or "▏"
		return prefix .. MiniTabline.default_format(buf_id, label) .. suffix
	end,
	tabpage_section = "left",
})
-- }}}

-- mini.statusline {{{
local diag_signs = {
	HINT = "%#DiagnosticHint#󰌶 ",
	ERROR = "%#DiagnosticError#󰅚 ",
	INFO = "%#DiagnosticInfo# ",
	WARN = "%#DiagnosticWarn#󰀪 ",
}

local active_statusline_content = function()
	local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
	local git = MiniStatusline.section_git({ trunc_width = 40 })
	local diff = MiniStatusline.section_diff({ trunc_width = 75 })
	local diagnostics = MiniStatusline.section_diagnostics({ trunc_width = 75, signs = diag_signs })
	diagnostics = diagnostics .. "%#MiniStatuslineDevinfo#"
	local lsp = MiniStatusline.section_lsp({ trunc_width = 75 })
	local filename = MiniStatusline.section_filename({ trunc_width = 140 })
	local fileinfo = MiniStatusline.section_fileinfo({ trunc_width = 120 })
	local location = MiniStatusline.section_location({ trunc_width = 75 })
	local search = MiniStatusline.section_searchcount({ trunc_width = 75 })

	return MiniStatusline.combine_groups({
		{ hl = mode_hl, strings = { mode } },
		{ hl = "MiniStatuslineDevinfo", strings = { diagnostics, git, diff } },
		"%<", -- Mark general truncate point
		{ hl = "MiniStatuslineFilename", strings = { filename } },
		"%=", -- End left alignment
		{ hl = "MiniStatuslineFileinfo", strings = { lsp, fileinfo } },
		{ hl = mode_hl, strings = { search, location } },
	})
end
require("mini.statusline").setup({
	content = {
		active = active_statusline_content,
	},
})
-- }}}

-- Run later {{{1
Config.later(function()
	-- mini.icons {{{2
	require("mini.icons").setup()
	MiniIcons.mock_nvim_web_devicons()
	MiniIcons.tweak_lsp_kind()
	-- }}}

	-- mini.pairs {{{2
	require("mini.pairs").setup({
		mappings = {
			[">"] = { action = "close", pair = "><" },
		},
	})
	-- }}}

	-- mini.indentscope {{{2
	require("mini.indentscope").setup({
		symbol = "│",
		options = {
			border = "both",
		},
	})
	-- }}}

	-- mini.cursorword + mini.trailspace {{{2
	require("mini.cursorword").setup()
	require("mini.trailspace").setup()
	-- }}}

	-- mini.extra {{{2
	require("mini.extra").setup()
	-- }}}

	-- mini.hipatterns {{{2
	local hi_words = MiniExtra.gen_highlighter.words
	require("mini.hipatterns").setup({
		highlighters = {
			todo = hi_words({ "TODO", "Todo", "todo" }, "MiniHipatternsTodo"),
			fixme = hi_words({ "FIXME", "Fixme", "fixme" }, "MiniHipatternsFixme"),
			hack = hi_words({ "HACK", "Hack", "hack" }, "MiniHipatternsHack"),
			note = hi_words({ "NOTE", "Note", "note" }, "MiniHipatternsNote"),
			due_date = {
				pattern = "due:%d%d%d%d%-%d%d%-%d%d",
				group = function(_, match)
					local today = os.date("%Y-%m-%d")
					local today_ts = Config.to_epoch(today)
					local match_ts = Config.to_epoch(match:match("due:(%d%d%d%d%-%d%d%-%d%d)"))

					if match == "due:" .. today then
						return "MiniHipatternsDueToday"
					elseif match_ts < today_ts then
						return "MiniHipatternsDueLate"
					else
						return "MiniHipatternsDueGeneral"
					end
				end,
			},
		},
	})
	-- }}}

	-- mini.pick {{{2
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
	-- }}}

	-- mini.git + mini.diff {{{2
	require("mini.diff").setup({
		view = {
			--- @type 'sign' | 'number'.
			style = "number",
			signs = { add = "┃", change = "┃", delete = "_" },
			priority = 199,
		},
		source = nil,
		delay = {
			text_change = 200,
		},
		mappings = {
			apply = "gh",
			reset = "gH",
			textobject = "gh",
			goto_first = "[H",
			goto_prev = "[h",
			goto_next = "]h",
			goto_last = "]H",
		},
		options = {
			algorithm = "histogram",
			indent_heuristic = true,
			linematch = 60,
			wrap_goto = false,
		},
	})
	require("mini.git").setup()
	-- }}}

	-- mini.bufremove + mini.ai + mini.surround {{{2
	require("mini.bufremove").setup()
	require("mini.ai").setup()
	require("mini.surround").setup()
	-- }}}

	-- mini.clue {{{2
	local clue = require("mini.clue")
	clue.setup({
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
		clues = {
			{ mode = "n", keys = "<leader>m", desc = "+Markdown" },
			{ mode = "n", keys = "<leader>S", desc = "+Spellcheck" },
			{ mode = "n", keys = "<leader>t", desc = "+Pick" },
			{ mode = "n", keys = "<leader>k", desc = "+REPL" },
			{ mode = "n", keys = "<leader>tg", desc = "+Git Pick" },
			{ mode = "n", keys = "<leader>l", desc = "+LSP commands" },
			{ mode = "n", keys = "<leader>a", desc = "+AI" },
			{ mode = "x", keys = "<leader>a", desc = "+AI" },
			clue.gen_clues.square_brackets(),
			clue.gen_clues.builtin_completion(),
			clue.gen_clues.g(),
			clue.gen_clues.marks(),
			clue.gen_clues.registers(),
			clue.gen_clues.windows(),
			clue.gen_clues.z(),
		},
		window = {
			delay = 100,
		},
	})
	-- }}}

	-- mini.cmdline {{{2
	require("mini.cmdline").setup({
		autocomplete = {
			delay = 600,
		},
	})
	-- }}}

	-- mini.notify history {{{2
	Config.nm("<leader>hn", MiniNotify.show_history, "Open history")
	-- }}}
end)
-- }}}

-- vim: fdm=marker fdl=0
