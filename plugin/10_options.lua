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
vim.opt.spelllang = Config.opts.locale.spelllang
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
local nf = Config.opts.nerd_font
diag.config({
	underline = { severity = { min = diag.severity.WARN } },
	virtual_text = { severity = { min = diag.severity.ERROR } },
	signs = {
		text = {
			[diag.severity.HINT] = nf and "󰌶" or "H",
			[diag.severity.ERROR] = nf and "󰅚" or "E",
			[diag.severity.INFO] = nf and "" or "I",
			[diag.severity.WARN] = nf and "󰀪" or "W",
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

-- vim: fdm=marker fdl=0
