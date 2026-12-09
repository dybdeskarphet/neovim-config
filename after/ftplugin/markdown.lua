-- Initialize plugins {{{
vim.api.nvim_create_autocmd("PackChanged", {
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
	gh("MeanderingProgrammer/render-markdown.nvim"),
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

-- render-markdown.nvim {{{
require("render-markdown").setup({
	heading = {
		enabled = true,
		sign = true,
		position = "inline",
		icons = { "# ", "## ", "### ", "#### ", "##### ", "###### " },
		signs = { " " },
		width = "block", -- full, block
		left_margin = 0,
		left_pad = 3,
		right_pad = 3,
		min_width = 0,
		border = true,
		border_virtual = false,
		border_prefix = false,
		above = "▄",
		below = "▀",
		backgrounds = {
			"RenderMarkdownH1Bg",
			"RenderMarkdownH2Bg",
			"RenderMarkdownH3Bg",
			"RenderMarkdownH4Bg",
			"RenderMarkdownH5Bg",
			"RenderMarkdownH6Bg",
		},
		-- The 'level' is used to index into the list using a clamp
		-- Highlight for the heading and sign icons
		foregrounds = {
			"RenderMarkdownH1",
			"RenderMarkdownH2",
			"RenderMarkdownH3",
			"RenderMarkdownH4",
			"RenderMarkdownH5",
			"RenderMarkdownH6",
		},
	},
	bullet = {
		-- Turn on / off list bullet rendering
		enabled = true,
		-- Replaces '-'|'+'|'*' of 'list_item'
		-- How deeply nested the list is determines the 'level', how far down at that level determines the 'index'
		-- If a function is provided both of these values are passed in using 1 based indexing
		-- If a list is provided we index into it using a cycle based on the level
		-- If the value at that level is also a list we further index into it using a clamp based on the index
		-- If the item is a 'checkbox' a conceal is used to hide the bullet instead
		icons = { "", "", "", "" },
		-- Replaces 'n.'|'n)' of 'list_item'
		-- How deeply nested the list is determines the 'level', how far down at that level determines the 'index'
		-- If a function is provided both of these values are passed in using 1 based indexing
		-- If a list is provided we index into it using a cycle based on the level
		-- If the value at that level is also a list we further index into it using a clamp based on the index
		-- Padding to add to the left of bullet point
		ordered_icons = function(ctx)
			local value = vim.trim(ctx.value)
			local index = tonumber(value:sub(1, #value - 1))
			return ("%d."):format(index > 1 and index or ctx.index)
		end,
		left_pad = 0,
		-- Padding to add to the right of bullet point
		right_pad = 0,
		-- Highlight for the bullet icon
		highlight = "RenderMarkdownBullet",
	},
	checkbox = {
		enabled = true,
		--  inline:  underlying text is concealed resulting in a left aligned icon
		--  overlay: result is left padded with spaces to hide any additional text
		position = "inline",
		unchecked = {
			icon = "󰄱 ",
			highlight = "RenderMarkdownUnchecked",
			scope_highlight = nil,
		},
		checked = {
			icon = "󰱒 ",
			highlight = "RenderMarkdownChecked",
			--   'raw':             Matched against the raw text of a 'shortcut_link'
			--   'rendered':        Replaces the 'raw' value when rendering
			--   'highlight':       Highlight for the 'rendered' icon
			--   'scope_highlight': Highlight for item associated with custom checkbox
		},
		custom = {
			todo = {
				raw = "[-]",
				rendered = "󰥔 ",
				highlight = "String",
				scope_highlight = nil,
			},
			none = {
				raw = "[?]",
				rendered = "󰟢 ",
				highlight = "GruvboxMinimalBlue",
				scope_highlight = nil,
			},
		},
	},
	latex = {
		enabled = true,
		render_modes = false,
		converter = { "utftex", "latex2text" },
		highlight = "RenderMarkdownMath",
		position = "center",
		top_pad = 0,
		bottom_pad = 0,
	},
	code = {
		border = "thin",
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
