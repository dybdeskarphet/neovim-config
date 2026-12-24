-- Initialize plugins {{{
add({ gh("dybdeskarphet/min.nvim") })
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
		local prefix = (function(buf_id)
			return buf_id == vim.api.nvim_get_current_buf() and "▎" or "▏"
		end)(buf_id)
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
	-- local location = ' %l/%L │  %c/%{virtcol("$")-1}'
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

-- min.nvim {{{
require("min").setup({
	flavor = "kanagawa",
	transparent = true,
	contrast = "low",
	theme = "dark",
	markdown_docstring = {
		python = true,
	},
})
cmd.colorscheme("min")
-- }}}

-- ui2 {{{
-- opt.cmdheight = 0
require("vim._core.ui2").enable({
	enable = true,
	msg = {
		targets = {
			[""] = "msg",
			empty = "cmd",
			bufwrite = "msg",
			confirm = "cmd",
			emsg = "pager",
			echo = "msg",
			echomsg = "msg",
			echoerr = "pager",
			completion = "cmd",
			list_cmd = "pager",
			lua_error = "pager",
			lua_print = "msg",
			progress = "pager",
			rpc_error = "pager",
			quickfix = "msg",
			search_cmd = "cmd",
			search_count = "cmd",
			shell_cmd = "pager",
			shell_err = "pager",
			shell_out = "pager",
			shell_ret = "msg",
			undo = "msg",
			verbose = "pager",
			wildlist = "cmd",
			wmsg = "msg",
			typed_cmd = "cmd",
		},
		cmd = {
			height = 0.5,
		},
		dialog = {
			height = 0.5,
		},
		msg = {
			height = 0.3,
			timeout = 5000,
		},
		pager = {
			height = 0.5,
		},
	},
})
-- }}}

-- Run later {{{1
later(function()
	-- Initialize plugins {{{
	add({
		gh("nvim-treesitter/nvim-treesitter"),
		gh("MeanderingProgrammer/render-markdown.nvim"),
	})
	-- }}}

	-- render-markdown.nvim {{{
	require("render-markdown").setup({
		file_types = { "markdown", "codecompanion" },
		heading = {
			enabled = true,
			sign = true,
			position = "inline",
			icons = { "# ", "## ", "### ", "#### ", "##### ", "###### " },
			signs = { " " },
			width = "block", -- full, block
			left_margin = 0,
			left_pad = 3,
			right_pad = 3,
			min_width = 0,
			border = true,
			border_virtual = false,
			border_prefix = false,
			above = "▄",
			below = "▀",
			backgrounds = {
				"RenderMarkdownH1Bg",
				"RenderMarkdownH2Bg",
				"RenderMarkdownH3Bg",
				"RenderMarkdownH4Bg",
				"RenderMarkdownH5Bg",
				"RenderMarkdownH6Bg",
			},
			-- The 'level' is used to index into the list using a clamp
			-- Highlight for the heading and sign icons
			foregrounds = {
				"RenderMarkdownH1",
				"RenderMarkdownH2",
				"RenderMarkdownH3",
				"RenderMarkdownH4",
				"RenderMarkdownH5",
				"RenderMarkdownH6",
			},
		},
		bullet = {
			-- Turn on / off list bullet rendering
			enabled = true,
			-- Replaces '-'|'+'|'*' of 'list_item'
			-- How deeply nested the list is determines the 'level', how far down at that level determines the 'index'
			-- If a function is provided both of these values are passed in using 1 based indexing
			-- If a list is provided we index into it using a cycle based on the level
			-- If the value at that level is also a list we further index into it using a clamp based on the index
			-- If the item is a 'checkbox' a conceal is used to hide the bullet instead
			icons = { "", "", "", "" },
			-- Replaces 'n.'|'n)' of 'list_item'
			-- How deeply nested the list is determines the 'level', how far down at that level determines the 'index'
			-- If a function is provided both of these values are passed in using 1 based indexing
			-- If a list is provided we index into it using a cycle based on the level
			-- If the value at that level is also a list we further index into it using a clamp based on the index
			-- Padding to add to the left of bullet point
			ordered_icons = function(ctx)
				local value = vim.trim(ctx.value)
				local index = tonumber(value:sub(1, #value - 1))
				return ("%d."):format(index > 1 and index or ctx.index)
			end,
			left_pad = 0,
			-- Padding to add to the right of bullet point
			right_pad = 0,
			-- Highlight for the bullet icon
			highlight = "RenderMarkdownBullet",
		},
		checkbox = {
			enabled = true,
			--  inline:  underlying text is concealed resulting in a left aligned icon
			--  overlay: result is left padded with spaces to hide any additional text
			position = "inline",
			unchecked = {
				icon = "󰄱 ",
				highlight = "RenderMarkdownUnchecked",
				scope_highlight = nil,
			},
			checked = {
				icon = "󰱒 ",
				highlight = "RenderMarkdownChecked",
				--   'raw':             Matched against the raw text of a 'shortcut_link'
				--   'rendered':        Replaces the 'raw' value when rendering
				--   'highlight':       Highlight for the 'rendered' icon
				--   'scope_highlight': Highlight for item associated with custom checkbox
			},
			custom = {
				todo = {
					raw = "[-]",
					rendered = "󰥔 ",
					highlight = "String",
					scope_highlight = nil,
				},
				none = {
					raw = "[?]",
					rendered = "󰟢 ",
					highlight = "GruvboxMinimalBlue",
					scope_highlight = nil,
				},
			},
		},
		latex = {
			enabled = true,
			render_modes = false,
			converter = { "utftex", "latex2text" },
			highlight = "RenderMarkdownMath",
			position = "center",
			top_pad = 0,
			bottom_pad = 0,
		},
		code = {
			border = "thin",
		},
	})
	-- }}}

	-- mini.indent {{{2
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
					local today_ts = toEpoch(today)
					local match_ts = toEpoch(match:match("due:(%d%d%d%d%-%d%d%-%d%d)"))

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
-- }}}

-- vim: fdm=marker fdl=0
