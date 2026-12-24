Config.later(function()
	-- mini.icons {{{
	require("mini.icons").setup({
		style = Config.opts.nerd_font and "glyph" or "ascii",
	})
	MiniIcons.mock_nvim_web_devicons()
	MiniIcons.tweak_lsp_kind()
	-- }}}

	-- mini.pairs {{{
	require("mini.pairs").setup({
		mappings = {
			[">"] = { action = "close", pair = "><" },
		},
	})
	-- }}}

	-- mini.indentscope {{{
	require("mini.indentscope").setup({
		symbol = "│",
		options = {
			border = "both",
		},
	})
	-- }}}

	-- mini.cursorword + mini.trailspace {{{
	require("mini.cursorword").setup()
	require("mini.trailspace").setup()
	-- }}}

	-- mini.bufremove + mini.ai + mini.surround {{{
	require("mini.bufremove").setup()
	require("mini.ai").setup()
	require("mini.surround").setup()
	-- }}}

	-- mini.extra {{{
	require("mini.extra").setup()
	-- }}}

	-- mini.hipatterns {{{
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
end)

-- vim: fdm=marker fdl=0
