-- treesitter indentation {{{
local tsx_filetypes = { "typescriptreact", "javascriptreact" }

local function tsx_indent()
	local lnum = vim.v.lnum
	local line = vim.fn.getline(lnum)

	if line:match("^%s*%)") then
		local pnum = vim.fn.prevnonblank(lnum - 1)
		while pnum > 0 do
			local pline = vim.fn.getline(pnum)
			if pline:match("return%s*%(") then
				return vim.fn.indent(pnum)
			end
			pnum = vim.fn.prevnonblank(pnum - 1)
		end
	end

	local prevlnum = vim.fn.prevnonblank(lnum - 1)
	if prevlnum > 0 then
		local prevline = vim.fn.getline(prevlnum)
		if prevline:match("return%s*%($") then
			return vim.fn.indent(prevlnum) + vim.fn.shiftwidth()
		end
	end

	local ok, indent = pcall(require, "nvim-treesitter.indent")
	if ok and indent and indent.get_indent then
		local res = indent.get_indent(lnum)
		if res and res >= 0 then
			return res
		end
	end

	return vim.fn.GetTypescriptIndent()
end

vim.api.nvim_create_autocmd("FileType", {
	pattern = "*",
	callback = function(args)
		pcall(vim.treesitter.start, args.buf)
		local ft = vim.bo[args.buf].filetype
		if vim.tbl_contains(tsx_filetypes, ft) then
			vim.b[args.buf].did_indent = 1
			vim.bo[args.buf].indentexpr = tsx_indent
		else
			vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})
-- }}}

-- treesitter-context {{{
require("treesitter-context").setup({
	enable = true,
	multiwindow = true,
	max_lines = 1,
	min_window_height = 0,
	line_numbers = true,
	multiline_threshold = 20,
	trim_scope = "outer",
	mode = "topline",
	separator = nil,
	zindex = 20,
	on_attach = nil,
})
-- }}}

-- nvim-ts-autotag {{{
require("nvim-ts-autotag").setup({
	opts = {
		enable_close = true,
		enable_rename = true,
		enable_close_on_slash = true,
	},
})
-- }}}

-- TSCheck command {{{
vim.api.nvim_create_user_command("TSCheck", function()
	local is_active = tostring(vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] ~= nil)
	vim.notify("Is TS Active: " .. is_active)
end, {})
-- }}}

-- TS Folding {{{
vim.go.foldmethod = "expr"
vim.go.foldexpr = "v:lua.vim.treesitter.foldexpr()"
-- }}}

-- Trigger Treesitter for already loaded buffers and set up folding {{{
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
	if vim.api.nvim_buf_is_loaded(buf) then
		if pcall(vim.treesitter.start, buf) then
			for _, win in ipairs(vim.fn.win_findbuf(buf)) do
				if vim.wo[win].foldmethod == "manual" then
					vim.wo[win].foldmethod = "expr"
					vim.wo[win].foldexpr = "v:lua.vim.treesitter.foldexpr()"
				end
			end
		end
	end
end
-- }}}

-- vim: fdm=marker fdl=0
