if not vim.g._markdown_plugins_loaded then
	vim.g._markdown_plugins_loaded = true

	-- Initialize plugins {{{
	local pack_group = vim.api.nvim_create_augroup("MarkdownPreviewPack", { clear = true })
	vim.api.nvim_create_autocmd("PackChanged", {
		group = pack_group,
		callback = function(ev)
			local data = ev.data
			if data.spec.name == "markdown-preview.nvim" and data.kind ~= "delete" then
				local cmd = vim.fn.has("win32") == 1 and { "cmd.exe", "/c", "install.cmd" } or { "./install.sh" }
				vim.system(cmd, { cwd = data.path .. "/app" }):wait()
			end
		end,
	})

	add({
		gh("nvim-treesitter/nvim-treesitter"),
		gh("arminveres/md-pdf.nvim"),
		gh("Myzel394/easytables.nvim"),
		gh("sammaji/markdown-preview.nvim"),
	})
	-- }}}

	-- md-pdf.nvim {{{
	require("md-pdf").setup({
		pdf_engine = "typst",
		margins = "2cm",
		toc = true,
		pandoc_user_args = {
			"--metadata-file",
			vim.fn.stdpath("config") .. "/pandoc/typst.yaml",
			"--lua-filter",
			vim.fn.stdpath("config") .. "/pandoc/mermaid.lua",
		},
		preview_cmd = function()
			return "zathura"
		end,
	})
	-- }}}

	-- markdown-preview {{{
	require("markdown-preview").setup({
		theme = "dark",
		browser = { "brave", "--new-window" },
		preview_options = {
			sync_scroll_type = "top",
			front_matter = "panel",
		},
	})
	-- }}}

	-- easytables.nvim {{{
	require("easytables").setup()
	-- }}}

	-- Keybindings {{{
	nm("<leader>mp", "<cmd>MarkdownPreview<CR>", "Preview markdown file")
	nm("<leader>mt", "<cmd>RenderMarkdown toggle<CR>", "Toggle markdown rendering")
	nm("<leader>mc", function()
		require("md-pdf").convert_md_to_pdf()
	end, "Convert markdown file to PDF")
	-- }}}
end

-- Todo markdown linter {{{
local todo_lint_ns = vim.api.nvim_create_namespace("todo_markdown_lint")

local function is_valid_date(str)
	local y, m, d = str:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
	if not y then
		return false
	end
	local mn, dn = tonumber(m), tonumber(d)
	return mn >= 1 and mn <= 12 and dn >= 1 and dn <= 31
end

local function lint_todo_markdown(bufnr)
	local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
	local enabled = false
	local in_code_scan = false
	for _, line in ipairs(lines) do
		if line:match("^%s*```") then
			in_code_scan = not in_code_scan
		elseif not in_code_scan and line:match("^%s*<!%-%-%s*lint:%s*todo%s*%-%->%s*$") then
			enabled = true
			break
		end
	end

	if not enabled then
		vim.diagnostic.set(todo_lint_ns, bufnr, {})
		return
	end

	local diags = {}
	local in_code = false

	for idx, line in ipairs(lines) do
		if line:match("^%s*```") then
			in_code = not in_code
		elseif not in_code then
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
		end
	end

	vim.diagnostic.set(todo_lint_ns, bufnr, diags)
end

local cur_buf = vim.api.nvim_get_current_buf()
local todo_lint_group = vim.api.nvim_create_augroup("TodoMarkdownLint_" .. cur_buf, { clear = true })
vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave", "TextChanged" }, {
	group = todo_lint_group,
	buffer = cur_buf,
	callback = function(ev)
		lint_todo_markdown(ev.buf)
	end,
})
lint_todo_markdown(cur_buf)
-- }}}

-- vim: fdm=marker fdl=0
