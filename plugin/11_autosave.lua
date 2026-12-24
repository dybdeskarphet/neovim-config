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

-- vim: fdm=marker fdl=0
