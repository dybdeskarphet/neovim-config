-- Global {{{
Config.nm("<leader>w", "<c-w>", "Press Ctrl-W")
-- }}}

-- Clipboard {{{
Config.nm("<leader>p", '"+p', "Paste the clipboard after the cursor")
Config.nm("<leader>P", '"+P', "Paste the clipboard before the cursor")
Config.vm("<leader>p", '"+p', "Replace selection with clipboard")
Config.vm("<leader>P", '"+P', "Replace selection with clipboard")
vim.keymap.set({ "v", "n" }, "<leader>y", '"+y', { noremap = true, desc = "Use yank options with system clipboard" })
-- }}}

-- Window Management {{{
Config.nm("<A-S-l>", "<cmd>wincmd L<cr>", "Move to far right")
Config.nm("<A-S-h>", "<cmd>wincmd H<cr>", "Move to far left")
Config.nm("<A-S-j>", "<cmd>wincmd J<cr>", "Move to far bottom")
Config.nm("<A-S-k>", "<cmd>wincmd K<cr>", "Move to far top")
Config.nm("<A-C-k>", "<cmd>resize +5<cr>", "Increase the height of current window")
Config.nm("<A-C-j>", "<cmd>resize -5<cr>", "Decrease the height of current window")
-- }}}

-- Spellcheck {{{
Config.nm("<leader>Ss", "<cmd>set spell<cr>", "Enable Turkish spellcheck")
Config.nm("<leader>Su", "<cmd>set nospell<cr>", "Disable Turkish spellcheck")
-- }}}

-- Terminal {{{
Config.nm("<leader>T", "<cmd>botright 10split | term<cr>", "Open a terminal window")
Config.tm("<Esc>", "<C-\\><C-n>", "Exit terminal insert mode")
-- }}}

-- Undotree {{{
Config.nm("<leader>u", function()
	require("undotree").open({
		command = math.floor(vim.api.nvim_win_get_width(0) / 3) .. "vnew",
	})
end, "Toggle Undotree")
-- }}}

-- Buffers & Splits {{{
Config.nm("<A-q>", function()
	require("mini.bufremove").delete()
end, "Delete the buffer")
Config.nm("<A-l>", "<cmd>bn<cr>", "Focus on the next buffer")
Config.nm("<A-h>", "<cmd>bp<cr>", "Focus on the previous buffer")
Config.nm("<leader>\\", "<cmd>vsplit<cr>", "Create a vertical split")
Config.nm("<leader>-", "<cmd>split<cr>", "Create a horizontal split")
-- }}}

-- Move visual blocks {{{
Config.vm("K", ":m '<-2<CR>gv=gv", "Move the visual block up")
Config.vm("J", ":m '>+1<CR>gv=gv", "Move the visual block down")
-- }}}

-- Convenience {{{
vim.keymap.set("n", "<esc><esc>", ":noh<cr>", { noremap = true, silent = true, desc = "Clear highlights" })
-- }}}

-- Messages {{{
vim.api.nvim_create_user_command("Messages", function()
	local buf = vim.api.nvim_create_buf(false, true)

	vim.cmd("vsplit")
	vim.api.nvim_win_set_buf(0, buf)

	local msgs = vim.fn.execute("messages")
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(msgs, "\n"))

	vim.bo[buf].modifiable = false
	vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
end, { desc = "Open messages" })
Config.nm("<leader>hm", "<cmd>Messages<cr>", "Open messages")
-- }}}

-- vim: fdm=marker fdl=0
