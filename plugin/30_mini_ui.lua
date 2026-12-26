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

-- vim: fdm=marker fdl=0
