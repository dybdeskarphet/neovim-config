local h = require("helpers")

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

-- Undo {{{
vim.opt.undofile = true
local undodir = vim.fn.expand("~/.cache/nvim_undo")
if vim.fn.isdirectory(undodir) == 0 then
	vim.fn.mkdir(undodir, "p")
end
vim.opt.undodir = undodir
-- }}}

-- Searching {{{
vim.opt.hlsearch = true
vim.opt.incsearch = true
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
vim.opt.wildmenu = true
vim.opt.wildmode = "longest:full,full"
-- }}}

-- Themeing {{{
vim.opt.cursorline = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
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
	"netrw",
	"netrwPlugin",
	"netrwSettings",
	"netrwFileHandlers",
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

-- Mappings {{{1
-- Global {{{2
h.nm("<leader>w", "<c-w>", "Press Ctrl-W")
-- }}}
-- Clipboard {{{2
h.nm("<leader>p", '"+p', "Paste the clipboard after the cursor")
h.nm("<leader>P", '"+P', "Paste the clipboard before the cursor")
h.vm("<leader>p", '"+p', "Replace selection with clipboard")
h.vm("<leader>P", '"+P', "Replace selection with clipboard")
vim.keymap.set({ "v", "n" }, "<leader>y", '"+y', { noremap = true, desc = "Use yank options with system clipboard" })
-- }}}
-- Window Management {{{2
h.nm("<A-S-l>", "<cmd>wincmd L<cr>", "Move to far right")
h.nm("<A-S-h>", "<cmd>wincmd H<cr>", "Move to far left")
h.nm("<A-S-j>", "<cmd>wincmd J<cr>", "Move to far bottom")
h.nm("<A-S-k>", "<cmd>wincmd K<cr>", "Move to far top")
h.nm("<A-C-k>", "<cmd>resize +5<cr>", "Increase the height of current window")
h.nm("<A-C-j>", "<cmd>resize -5<cr>", "Decrease the height of current window")
-- }}}
-- Spellcheck {{{2
h.nm("<leader>Ss", "<cmd>set spell<cr>", "Enable Turkish spellcheck")
h.nm("<leader>Su", "<cmd>set nospell<cr>", "Disable Turkish spellcheck")
-- }}}
-- Open terminal {{{2
h.nm("<leader>T", function()
	vim.cmd.vnew()
	vim.cmd.term()
	vim.cmd.wincmd("J")
	vim.api.nvim_win_set_height(0, 10)
end, "Open a terminal window")
h.tm("<Esc>", "<C-\\><C-n>", "Exit terminal insert mode")
-- }}}
-- Delete a buffer {{{2
h.nm("<A-q>", function()
	require("mini.bufremove").delete()
end, "Delete the buffer")
-- }}}
-- Move visual blocks {{{2
h.vm("K", ":m '<-2<CR>gv=gv", "Move the visual block up")
h.vm("J", ":m '>+1<CR>gv=gv", "Move the visual block down")
-- }}}
-- Mappings for convenience {{{2
vim.keymap.set("n", "<esc><esc>", ":noh<cr>", { noremap = true, silent = true, desc = "Clear highlights" })
-- }}}
-- Create splits {{{2
h.nm("<leader>\\", "<cmd>vsplit<cr>", "Create a vertical split")
h.nm("<leader>-", "<cmd>split<cr>", "Create a horizontal split")
-- }}}
-- Buffer movement {{{2
h.nm("<A-l>", "<cmd>bn<cr>", "Focus on the next buffer")
h.nm("<A-h>", "<cmd>bp<cr>", "Focus on the previous buffer")
-- }}}

-- vim: fdm=marker fdl=0
