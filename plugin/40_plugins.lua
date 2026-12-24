-- Colorscheme (min.nvim) {{{
require("min").setup({
	flavor = "kanagawa",
	transparent = true,
	contrast = "low",
	theme = "dark",
	markdown_docstring = {
		python = true,
	},
})
vim.cmd.colorscheme("min")
-- }}}

-- vimtex {{{
vim.g.vimtex_view_method = "zathura"
vim.g.vimtex_view_general_viewer = "zathura"
vim.g.vimtex_compiler_method = "latexrun"
-- }}}

-- Treesitter {{{1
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

require("nvim-ts-autotag").setup({
	opts = {
		enable_close = true,
		enable_rename = true,
		enable_close_on_slash = true,
	},
})

vim.api.nvim_create_user_command("TSCheck", function()
	local is_active = tostring(vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] ~= nil)
	vim.notify("Is TS Active: " .. is_active)
end, {})

vim.go.foldmethod = "expr"
vim.go.foldexpr = "v:lua.vim.treesitter.foldexpr()"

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

-- Run later {{{1
Config.later(function()
	-- blink.cmp {{{2
	require("blink.cmp").setup({
		keymap = {
			preset = "default",
			["<C-k>"] = { "select_prev", "fallback" },
			["<C-j>"] = { "select_next", "fallback" },
			["<CR>"] = { "accept", "fallback" },
			["<C-b>"] = { "scroll_documentation_up", "fallback" },
			["<C-f>"] = { "scroll_documentation_down", "fallback" },
			["<S-Tab>"] = { "snippet_forward", "fallback" },
			["<Tab>"] = { "fallback" },
		},
		sources = {
			default = { "snippets", "lsp", "path", "buffer", "env" },
			per_filetype = {
				codecompanion = { "codecompanion" },
			},
			providers = {
				codecompanion = {
					name = "CodeCompanion",
					module = "codecompanion.providers.completion.blink",
					enabled = true,
				},
				env = {
					name = "Env",
					module = "blink-cmp-env",
					opts = {
						show_braces = false,
						show_documentation_window = true,
					},
					should_show_items = function()
						return vim.tbl_contains({ "sh", "fish" }, vim.bo.filetype)
					end,
				},
				snippets = {
					opts = {
						friendly_snippets = true,
						extended_filetypes = {
							markdown = { "jekyll" },
							sh = { "shelldoc" },
							php = { "phpdoc" },
							cpp = { "unreal" },
						},
					},
				},
			},
		},
		fuzzy = { implementation = "prefer_rust_with_warning" },
		appearance = { nerd_font_variant = "mono" },
		completion = {
			keyword = { range = "prefix" },
			accept = { auto_brackets = { enabled = false } },
			ghost_text = { enabled = true },
			documentation = {
				auto_show = true,
				auto_show_delay_ms = 0,
				window = { border = "single" },
				treesitter_highlighting = true,
			},
			menu = {
				draw = {
					columns = {
						{ "label", "label_description" },
						{ "kind_icon", gap = 1, "kind" },
					},
					components = {
						kind_icon = {
							text = function(ctx)
								local kind_icon, _, _ = MiniIcons.get("lsp", ctx.kind)
								return kind_icon
							end,
							highlight = function(ctx)
								local _, hl, _ = MiniIcons.get("lsp", ctx.kind)
								return hl
							end,
						},
						kind = {
							highlight = function(ctx)
								local _, hl, _ = MiniIcons.get("lsp", ctx.kind)
								return hl
							end,
						},
					},
				},
				auto_show = true,
				auto_show_delay_ms = 0,
			},
		},
	})
	-- }}}

	-- render-markdown.nvim {{{2
	require("render-markdown").setup({
		file_types = { "markdown", "codecompanion" },
		heading = {
			enabled = true,
			sign = true,
			position = "inline",
			icons = { "# ", "## ", "### ", "#### ", "##### ", "###### " },
			signs = { " " },
			width = "block",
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
			enabled = true,
			icons = { "", "", "", "" },
			ordered_icons = function(ctx)
				local value = vim.trim(ctx.value)
				local index = tonumber(value:sub(1, #value - 1))
				return ("%d."):format(index > 1 and index or ctx.index)
			end,
			left_pad = 0,
			right_pad = 0,
			highlight = "RenderMarkdownBullet",
		},
		checkbox = {
			enabled = true,
			position = "inline",
			unchecked = {
				icon = "󰄱 ",
				highlight = "RenderMarkdownUnchecked",
				scope_highlight = nil,
			},
			checked = {
				icon = "󰱒 ",
				highlight = "RenderMarkdownChecked",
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
					highlight = "MinBlue",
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

	-- yazi.nvim {{{2
	require("yazi").setup({
		floating_window_scaling_factor = 0.85,
		floating_window_opts = {
			border = "rounded",
		},
	})
	vim.keymap.set("n", "T", function()
		require("yazi").yazi()
	end)
	-- }}}

	-- auto-save.nvim {{{2
	require("auto-save").setup({
		events = { "InsertLeave", "BufLeave" },
		silent = false,
	})
	-- }}}

	-- LSP {{{2
	vim.lsp.enable({
		"lua_ls",
		"fish_lsp",
		"tailwindcss",
		"basedpyright",
		"rust_analyzer",
		"marksman",
		"jsonls",
		"ts_ls",
		"cssls",
		"bashls",
		"texlab",
		"hyprls",
		"yamlls",
		"csharp_ls",
		"taplo",
		"tinymist",
		"svelte",
		"nixd",
	})

	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("LspDocumentColors", { clear = true }),
		callback = function(args)
			local client = vim.lsp.get_client_by_id(args.data.client_id)
			if client and client:supports_method("textDocument/documentColor") then
				vim.lsp.document_color.enable(true, { bufnr = args.buf })
			end
		end,
	})

	local lsp = vim.lsp
	Config.nm("<leader>x", function()
		MiniExtra.pickers.diagnostic()
	end, "Diagnostics picker")
	Config.nm("<leader>X", vim.diagnostic.setloclist, "Diagnostics loclist")
	Config.nm("<leader>lh", function()
		local filter = { bufnr = 0 }
		lsp.inlay_hint.enable(not lsp.inlay_hint.is_enabled(filter), filter)
	end, "Toggle inlay hints")
	Config.nm("<leader>d", function()
		vim.diagnostic.open_float(nil, { focusable = true })
	end, "Diagnostics float")
	Config.nm("<leader>la", function()
		lsp.buf.code_action()
	end, "Code action")
	Config.nm("<leader>ln", function()
		lsp.buf.rename()
	end, "Rename symbol")
	Config.nm("<leader>lr", function()
		MiniExtra.pickers.lsp({ scope = "references" })
	end, "List references")
	Config.nm("gd", function()
		lsp.buf.definition()
	end, "Go to definition")
	Config.nm("gD", function()
		lsp.buf.declaration()
	end, "Go to Declaration")
	Config.nm("<leader>lR", "<cmd>lsp restart<cr>", "Restart LSP")
	Config.nm("<leader>li", "<cmd>checkhealth vim.lsp<cr>", "Get LSP info")
	Config.nm("<leader>lp", "<cmd>lsp stop<cr>", "Stop LSP")
	Config.nm("<leader>ls", "<cmd>lsp start<cr>", "Start LSP")

	require("nvim-lightbulb").setup({
		autocmd = { enabled = true },
		sign = { enabled = false, text = "" },
		virtual_text = { enabled = true, text = "" },
	})
	-- }}}

	-- conform.nvim {{{2
	require("conform").setup({
		formatters_by_ft = {
			lua = { "stylua" },
			python = { "ruff_fix", "ruff_format" },
			rust = { "rustfmt" },
			html = { "prettierd", lsp_format = "fallback" },
			javascript = { "biome", lsp_format = "fallback" },
			typescript = { "biome", lsp_format = "fallback" },
			svelte = { "prettier", lsp_format = "fallback" },
			markdown = { "prettierd", lsp_format = "fallback" },
			typescriptreact = { "biome", lsp_format = "fallback" },
			javascriptreact = { "biome", lsp_format = "fallback" },
			sh = { "shfmt" },
			typst = { "typstyle", lsp_format = "fallback" },
			pkgbuild = { "shfmt" },
			PKGBUILD = { "shfmt" },
			nix = { "nixfmt", lsp_format = "fallback" },
			toml = { "taplo", lsp_format = "fallback" },
			fish = { lsp_format = "prefer" },
		},
		formatters = {
			shfmt = {
				prepend_args = { "-ln", "bash" },
			},
			ruff_fix = {
				append_args = { "--unfixable", "F401" },
			},
		},
		format_on_save = function(bufnr)
			if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
				return
			end
			return { timeout_ms = 2000, lsp_format = "fallback" }
		end,
	})

	vim.api.nvim_create_user_command("FormatDisable", function(args)
		if args.bang then
			vim.b.disable_autoformat = true
			vim.notify("Disabled autoformat for current buffer")
		else
			vim.g.disable_autoformat = true
			vim.notify("Disabled autoformat globally")
		end
	end, {
		desc = "Disable autoformat-on-save",
		bang = true,
	})
	vim.api.nvim_create_user_command("FormatEnable", function(args)
		if args.bang then
			vim.b.disable_autoformat = false
			vim.notify("Enabled autoformat for current buffer")
		else
			vim.b.disable_autoformat = false
			vim.g.disable_autoformat = false
			vim.notify("Enabled autoformat globally")
		end
	end, {
		desc = "Re-enable autoformat-on-save",
		bang = true,
	})
	Config.nm("<leader>lfe", "<cmd>FormatEnable!<cr>", "Enable formatting (buffer)")
	Config.nm("<leader>lfd", "<cmd>FormatDisable!<cr>", "Disable formatting (buffer)")
	Config.nm("<leader>F", function()
		require("conform").format({ bufnr = vim.api.nvim_get_current_buf() })
	end, "Format the buffer")
	-- }}}

	-- iron.nvim {{{2
	local function get_first_local_db()
		local files = vim.fn.glob("*.{db,sqlite,sqlite3}", true, true)
		if #files > 0 then
			return files[1]
		end
		return nil
	end

	local function sql_cmd()
		local db_file = get_first_local_db()
		if db_file then
			return { "sqlite3", db_file }
		end
		return { "sqlite3" }
	end

	local iron = require("iron.core")
	local common = require("iron.fts.common")

	iron.setup({
		config = {
			scratch_repl = true,
			repl_definition = {
				python = {
					command = { "uv", "run", "ipython", "--no-autoindent" },
					format = common.bracketed_paste_python,
					block_dividers = { "# %%", "#%%" },
					env = { PYTHON_BASIC_REPL = "1" },
				},
				sql = {
					command = sql_cmd,
					block_dividers = { "-- @block", "--@block" },
					format = function(lines)
						local clean_lines = {}
						for _, line in ipairs(lines) do
							if not string.match(line, "^%s*%-%-%s*@block") then
								table.insert(clean_lines, line)
							end
						end
						return { table.concat(clean_lines, " ") .. "\r" }
					end,
				},
				lua = {
					command = { "luajit" },
					block_dividers = { "-- %%", "--%%" },
				},
			},
			repl_filetype = function(_, ft)
				return ft
			end,
			dap_integration = true,
			repl_open_cmd = function()
				if vim.bo.filetype == "sql" then
					vim.cmd("botright 25 split")
				else
					vim.cmd("botright 100 vsplit")
				end
				return vim.api.nvim_get_current_win()
			end,
		},
		highlight = {
			italic = true,
		},
		ignore_blank_lines = true,
	})

	Config.nm("<leader>kr", function()
		vim.cmd("IronRepl")
	end, "Toggle REPL window")
	Config.nm("<leader>kR", function()
		vim.cmd("IronRestart")
	end, "Restart REPL")
	Config.nm("<leader>kx", iron.close_repl, "Close the REPL window")
	Config.vm("<leader>kc", iron.visual_send, "Send the selected lines to REPL")
	Config.nm("<leader>kl", iron.send_line, "Send the current line to REPL")
	Config.nm("<leader>kp", iron.send_paragraph, "Send the current paragraph to REPL")
	Config.nm("<leader>kf", iron.send_file, "Send the current file to REPL")
	Config.nm("<leader>ku", iron.send_until_cursor, "Send to REPL from start to cursor")
	Config.nm("<leader>kb", function()
		iron.send_code_block(false)
	end, "Send to code block to the REPL")
	Config.nm("<leader>kn", function()
		iron.send_code_block(true)
	end, "Send to code block to the REPL and move to next")
	Config.nm("<leader>k<cr>", function()
		iron.send(nil, string.char(13))
	end, "Send <CR> to REPL")
	Config.nm("<leader>kC", function()
		iron.send(nil, string.char(03))
	end, "Send Ctrl-C to REPL")
	Config.nm("<leader>kL", function()
		iron.send(nil, string.char(12))
	end, "Send Ctrl-L to REPL")
	Config.nm("<leader>kz", function()
		local term_win = {}
		for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
			if vim.bo[vim.api.nvim_win_get_buf(win)].buftype == "terminal" then
				table.insert(term_win, win)
			end
		end

		if #term_win ~= 1 then
			return print("Multiple terminals or no terminal found.")
		end

		term_win = term_win[1]

		if
			vim.api.nvim_win_get_width(term_win) > (vim.o.columns * 0.85)
			and vim.api.nvim_win_get_height(term_win) > (vim.o.lines * 0.85)
		then
			vim.cmd("wincmd = | wincmd p")
		else
			vim.api.nvim_set_current_win(term_win)
			vim.cmd("wincmd | | wincmd _")
		end
	end, "Toggle terminal zoom by size")
	-- }}}

	-- codecompanion.nvim {{{2
	require("codecompanion").setup({
		adapters = {
			acp = {
				agy = function()
					local helpers = require("codecompanion.adapters.acp.helpers")
					return {
						name = "agy",
						formatted_name = "Antigravity",
						type = "acp",
						roles = {
							llm = "assistant",
							user = "user",
						},
						commands = {
							default = { "agy", "acp" },
						},
						defaults = {
							mcpServers = {},
							timeout = 20000,
						},
						parameters = {
							protocolVersion = 1,
							clientCapabilities = {
								fs = { readTextFile = true, writeTextFile = true },
							},
							clientInfo = {
								name = "CodeCompanion.nvim",
								version = "1.0.0",
							},
						},
						handlers = {
							lifecycle = {
								setup = function()
									return true
								end,
								auth = function()
									return true
								end,
							},
							request = {
								build_messages = helpers.build_messages,
							},
						},
					}
				end,

				claude_code = function()
					return require("codecompanion.adapters").extend("claude_code", {
						commands = {
							default = { "claude-agent-acp" },
						},
					})
				end,
			},
			http = {
				copilot = function()
					return require("codecompanion.adapters").extend("copilot", {})
				end,
			},
		},

		interactions = {
			chat = {
				adapter = "agy",
			},
			inline = {
				adapter = "copilot",
			},
		},

		display = {
			diff = {
				provider = "mini_diff",
			},
		},

		rules = {
			opts = {
				chat = {
					enabled = false,
				},
				inline = {
					autoload = {},
				},
			},
		},
	})

	Config.nm("<leader>ac", "<cmd>CodeCompanionChat Toggle<cr>", "Toggle AI chat")
	Config.nm("<leader>aa", "<cmd>CodeCompanionActions<cr>", "AI actions")
	Config.vm("<leader>aa", "<cmd>CodeCompanionActions<cr>", "AI actions")
	Config.vm("<leader>aA", "<cmd>CodeCompanionChat Add<cr>", "Add selection to AI chat")
	vim.keymap.set(
		{ "n", "v" },
		"<leader>ai",
		"<cmd>CodeCompanion<cr>",
		{ noremap = true, desc = "AI inline prompt (Copilot)" }
	)
	-- }}}
end)
-- }}}

-- vim: fdm=marker fdl=0
