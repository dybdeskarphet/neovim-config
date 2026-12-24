if not vim.g._markdown_plugins_loaded then
	vim.g._markdown_plugins_loaded = true

	-- md-pdf.nvim {{{
	local pandoc_args = {}
	if Config.opts.pandoc.typst_metadata ~= "" then
		vim.list_extend(pandoc_args, { "--metadata-file", Config.opts.pandoc.typst_metadata })
	end
	if Config.opts.pandoc.mermaid_filter ~= "" then
		vim.list_extend(pandoc_args, { "--lua-filter", Config.opts.pandoc.mermaid_filter })
	end

	require("md-pdf").setup({
		pdf_engine = "typst",
		margins = "2cm",
		toc = true,
		pandoc_user_args = pandoc_args,
		preview_cmd = function()
			return Config.opts.pdf_viewer
		end,
	})
	-- }}}

	-- live-preview.nvim {{{
	require("livepreview.config").set({
		browser = Config.opts.browser,
		picker = "mini.pick",
		sync_scroll = true,
	})
	-- }}}

	-- easytables.nvim {{{
	require("easytables").setup()
	-- }}}

	-- Keybindings {{{
	Config.nm("<leader>mp", "<cmd>LivePreview start<CR>", "Preview markdown file")
	Config.nm("<leader>mt", "<cmd>RenderMarkdown toggle<CR>", "Toggle markdown rendering")
	Config.nm("<leader>mc", function()
		require("md-pdf").convert_md_to_pdf()
	end, "Convert markdown file to PDF")
	-- }}}
end

-- Todo markdown linter {{{
local ns = vim.api.nvim_create_namespace("todo_markdown_lint")
local group = vim.api.nvim_create_augroup("TodoMarkdownLint", { clear = false })

local function is_valid_date(str)
	local y, m, d = str:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
	if not y then
		return false
	end
	local mn, dn = tonumber(m), tonumber(d)
	return mn >= 1 and mn <= 12 and dn >= 1 and dn <= 31
end

local function iter_non_code_lines(lines, fn)
	local in_code = false
	for idx, line in ipairs(lines) do
		if line:match("^%s*```") then
			in_code = not in_code
		elseif not in_code then
			if fn(idx, line) == false then
				return
			end
		end
	end
end

local function lint(bufnr)
	local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
	local enabled = false

	iter_non_code_lines(lines, function(_, line)
		if line:match("^%s*<!%-%-%s*lint:%s*todo%s*%-%->%s*$") then
			enabled = true
			return false
		end
	end)

	if not enabled then
		vim.diagnostic.set(ns, bufnr, {})
		return
	end

	local diags = {}

	iter_non_code_lines(lines, function(idx, line)
		local rest, col
		local cb_end = line:match("^%- %[[ xX%?%-]%]%s*()")
		if cb_end then
			rest = line:sub(cb_end)
			col = cb_end - 1
		else
			local b_end = line:match("^%- ()")
			if b_end then
				rest = line:sub(b_end)
				col = b_end - 1
			end
		end

		if rest ~= nil then
			local topic, after_topic = rest:match("^%*%*%(([^%(%)]+)%)%*%*(.*)$")
			if not topic or vim.trim(topic) == "" then
				table.insert(diags, {
					lnum = idx - 1,
					col = col,
					severity = vim.diagnostic.severity.ERROR,
					source = "todo-lint",
					message = "add topic: **(topic)**",
				})
			else
				local after_date = after_topic
				local until_col, until_val, tail = after_topic:match("^%s+()%*%*%(until%s*([^%)]*)%)%*%*(.*)$")
				if until_val ~= nil then
					if not is_valid_date(vim.trim(until_val)) then
						table.insert(diags, {
							lnum = idx - 1,
							col = col + (#rest - #after_topic) + until_col - 1,
							severity = vim.diagnostic.severity.ERROR,
							source = "todo-lint",
							message = "invalid until date (use YYYY-MM-DD)",
						})
					end
					after_date = tail
				end

				if vim.trim(after_date) == "" then
					table.insert(diags, {
						lnum = idx - 1,
						col = col,
						severity = vim.diagnostic.severity.ERROR,
						source = "todo-lint",
						message = "missing task body",
					})
				end
			end
		end
	end)

	vim.diagnostic.set(ns, bufnr, diags)
end

local bufnr = vim.api.nvim_get_current_buf()
vim.api.nvim_clear_autocmds({ group = group, buf = bufnr })
vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave", "TextChanged" }, {
	group = group,
	buf = bufnr,
	callback = function(ev)
		lint(ev.buf)
	end,
})
lint(bufnr)
-- }}}

-- vim: fdm=marker fdl=0
