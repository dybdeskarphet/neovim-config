Config.later(function()
	local sources = {
		default = { "snippets", "lsp", "path", "buffer", "env" },
		per_filetype = {},
		providers = {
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
	}

	if Config.ai_enabled() then
		sources.per_filetype.codecompanion = { "codecompanion" }
		sources.providers.codecompanion = {
			name = "CodeCompanion",
			module = "codecompanion.providers.completion.blink",
			enabled = true,
		}
	end

	require("blink.cmp").setup({
		-- Keymap {{{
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
		-- }}}

		-- Sources {{{
		sources = sources,
		-- }}}

		-- Fuzzy & appearance {{{
		fuzzy = { implementation = "prefer_rust_with_warning" },
		appearance = { nerd_font_variant = Config.opts.nerd_font and "mono" or "normal" },
		-- }}}

		-- Completion {{{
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
		-- }}}
	})
end)

-- vim: fdm=marker fdl=0
