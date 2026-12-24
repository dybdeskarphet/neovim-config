-- Disable comments on pressing Enter {{{
vim.api.nvim_create_autocmd("FileType", {
	pattern = "*",
	callback = function()
		vim.opt_local.formatoptions:remove({ "c", "r", "o" })
	end,
	desc = "Disable annoying auto-commenting on Enter",
})
-- }}}

-- Leader Key {{{
vim.g.mapleader = " "
vim.g.maplocalleader = ","
-- }}}

-- Tabs {{{
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
-- }}}

-- Folding {{{
vim.opt.foldlevelstart = 99
-- }}}

-- Clipboard {{{
vim.opt.clipboard = ""
vim.opt.fixeol = false
-- }}}

-- Undo & autoread {{{
vim.opt.undofile = true
vim.opt.autoread = true
-- }}}

-- Spellcheck {{{
vim.opt.spelllang = "tr"
-- }}}

-- Search {{{
vim.opt.ignorecase = true
vim.opt.joinspaces = false
vim.opt.smartcase = true
vim.opt.showmatch = true
-- }}}

-- Window {{{
vim.opt.splitbelow = true
vim.opt.splitright = true
-- }}}

-- Wild Menu {{{
vim.opt.wildmode = "longest:full,full"
-- }}}

-- Themeing {{{
vim.opt.cursorline = true
vim.opt.number = true
vim.opt.relativenumber = true
-- }}}

-- <C-a>/<C-x> tweaks {{{
vim.opt.nf = "unsigned,bin,hex"
-- }}}

-- Disable Plugin Maps {{{
vim.g.no_plugin_maps = true
-- }}}

-- Diagnostics {{{
local diag = vim.diagnostic
diag.config({
	underline = { severity = { min = diag.severity.WARN } },
	virtual_text = { severity = { min = diag.severity.ERROR } },
	signs = {
		text = {
			[diag.severity.HINT] = "󰌶",
			[diag.severity.ERROR] = "󰅚",
			[diag.severity.INFO] = "",
			[diag.severity.WARN] = "󰀪",
		},
	},
})
-- }}}

-- Set filetype with extension {{{
vim.filetype.add({
	filename = {
		["dunstrc"] = "dosini",
	},
	pattern = {
		[".*.rasi"] = "rasi",
		[".*/hypr/.*%.conf"] = "hyprlang",
		[".*prompt.*%.txt"] = "markdown",
		[".*/waybar/.*%.css"] = "less",
		[".*.gtk.css"] = "less",
		[".*/gtk%-[34]%.0/.*%.css"] = "less",
	},
	extension = {
		corn = "corn",
	},
})
-- }}}

-- Disable Built-in Plugins {{{
local disabled_built_ins = {
	"gzip",
	"zip",
	"zipPlugin",
	"tar",
	"tarPlugin",
	"getscript",
	"getscriptPlugin",
	"vimball",
	"vimballPlugin",
	"2html_plugin",
	"logipat",
	"rrhelper",
	"matchit",
}
for _, plugin in pairs(disabled_built_ins) do
	vim.g["loaded_" .. plugin] = 1
end
-- }}}

-- Built-in optional packages {{{
vim.cmd.packadd("nohlsearch")
vim.cmd.packadd("nvim.undotree")
-- }}}

-- Auto-save {{{
vim.api.nvim_create_autocmd({ "InsertLeave", "BufLeave" }, {
	group = vim.api.nvim_create_augroup("AutoSave", { clear = true }),
	callback = function(ev)
		if
			vim.bo[ev.buf].modified
			and vim.bo[ev.buf].buftype == ""
			and vim.bo[ev.buf].modifiable
			and vim.api.nvim_buf_get_name(ev.buf) ~= ""
		then
			vim.cmd("update")
		end
	end,
	desc = "Auto-save modified buffers on InsertLeave/BufLeave",
})
-- }}}

-- ui2 {{{
vim.opt.cmdheight = 0
vim.opt.messagesopt:append("timeout:5000")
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
		dialog = {
			height = 0.5,
		},
		msg = {
			height = 0.3,
		},
		pager = {
			height = 0.5,
		},
	},
})
-- }}}

-- vim: fdm=marker fdl=0
