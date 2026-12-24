-- mini.notify {{{1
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

-- vim: fdm=marker fdl=0
