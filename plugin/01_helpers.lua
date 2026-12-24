-- mini.deps helpers {{{
later = function(callback)
	require("mini.misc").safely("later", callback)
end
-- }}}

-- Vim helpers {{{
b = vim.b
cmd = vim.cmd
fn = vim.fn
g = vim.g
go = vim.go
opt = vim.opt
wo = vim.wo
-- }}}

-- Keymap helpers {{{
---@type vim.keymap.set
map = vim.keymap.set

---@type vim.keymap.del
delmap = vim.keymap.del

-- Keyboard
---@param key string The keybinding to map
---@param command string|function The command or function to execute
---@param desc string Description of the command
function nm(key, command, desc)
	map("n", key, command, { noremap = true, desc = desc })
end

---@param key string
---@param command string|function
---@param desc string Description of the command
function im(key, command, desc)
	map("i", key, command, { noremap = true, desc = desc })
end

---@param key string
---@param command string|function
---@param desc string Description of the command
function vm(key, command, desc)
	map("v", key, command, { noremap = true, desc = desc })
end

---@param key string
---@param command string|function
---@param desc string Description of the command
function tm(key, command, desc)
	map("t", key, command, { noremap = true, desc = desc })
end
-- }}}

-- Other helpers {{{
function toEpoch(dateStr)
	local year, month, day = dateStr:match("(%d+)-(%d+)-(%d+)")
	return os.time({
		year = tonumber(year),
		month = tonumber(month),
		day = tonumber(day),
		hour = 0,
		min = 0,
		sec = 0,
	})
end
-- }}}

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
notify = vim.notify
-- }}}

-- vim: fdm=marker fdl=0
