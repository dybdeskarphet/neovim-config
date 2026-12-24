local h = require("helpers")

h.later(function()
	-- Custom LSP configurations {{{1
	-- basedpyright {{{2
	vim.lsp.config("basedpyright", {
		capabilities = {
			window = {
				workDoneProgress = false,
			},
		},
		root_markers = {
			"pyproject.toml",
			"setup.py",
			"setup.cfg",
			"requirements.txt",
			"Pipfile",
			"pyrightconfig.json",
			".git",
		},
		settings = {
			basedpyright = {
				analysis = { autoSearchPaths = true, useLibraryCodeForTypes = true },
			},
		},
	})
	-- }}}

	-- tailwindcss {{{2
	vim.lsp.config("tailwindcss", {
		root_dir = function(bufnr, on_dir)
			local root = vim.fs.root(bufnr, {
				"tailwind.config.js",
				"tailwind.config.cjs",
				"tailwind.config.mjs",
				"tailwind.config.ts",
				"postcss.config.js",
				"postcss.config.cjs",
				"postcss.config.mjs",
				"postcss.config.ts",
				"package.json",
			})
			if root and on_dir then
				on_dir(root)
			end
			return root
		end,
		settings = {
			tailwindCSS = {
				files = {
					exclude = {
						"**/.git/**",
						"**/node_modules/**",
						"**/result/**",
						"**/*.qcow2",
					},
				},
			},
		},
	})
	-- }}}

	-- ts_ls {{{2
	vim.lsp.config("ts_ls", {
		filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
		init_options = {
			preferences = {
				includeInlayParameterNameHints = "all",
				includeInlayParameterNameHintsWhenArgumentMatchesName = true,
				includeInlayFunctionParameterTypeHints = true,
				includeInlayVariableTypeHints = true,
				includeInlayPropertyDeclarationTypeHints = true,
				includeInlayFunctionLikeReturnTypeHints = true,
				includeInlayEnumMemberValueHints = true,
				importModuleSpecifierPreference = "non-relative",
			},
		},
	})
	-- }}}

	-- lua_ls {{{2
	vim.lsp.config("lua_ls", {
		settings = {
			Lua = {
				diagnostics = { globals = { "vim" } },
				workspace = {
					library = {
						vim.env.VIMRUNTIME,
						"${3rd}/luv/library",
						"${3rd}/busted/library",
					},
					checkThirdParty = false,
				},
				completion = { callSnippet = "Replace" },
			},
		},
	})
	-- }}}

	-- nixd {{{2
	vim.lsp.config("nixd", {
		cmd = { "nixd" },
		filetypes = { "nix" },
		root_markers = { "flake.nix", ".git" },
		settings = {
			nixd = {
				nixpkgs = {
					expr = "(builtins.getFlake (toString ./.)).inputs.nixpkgs.legacyPackages.x86_64-linux",
				},
				formatting = {
					command = { "nixfmt" },
				},
				options = {
					nixos = {
						expr = "(builtins.getFlake (toString ./.)).nixosConfigurations.nixos.options",
					},
					["home-manager"] = {
						expr = "(builtins.getFlake (toString ./.)).nixosConfigurations.nixos.options.home-manager.users.type.getSubOptions []",
					},
				},
			},
		},
	})
	-- }}}

	-- taplo {{{2
	vim.lsp.config("taplo", {
		filetypes = { "toml" },
		root_markers = {
			"*.toml",
			".git",
		},
	})
	-- }}}

	-- tinymist {{{2
	vim.lsp.config("tinymist", {
		cmd = { "tinymist" },
		filetypes = { "typst" },
		root_markers = {
			"typst.toml",
			".git",
			"main.typ",
		},
		settings = {
			formatterMode = "typstyle",
			exportPdf = "onSave",
			outputPath = "$root/$name",
			semanticTokens = "disable",
		},
		on_attach = function(client, bufnr)
			local root = client.root_dir or vim.fs.root(bufnr, { "typst.toml", ".git", "main.typ" })
			if root then
				local main_file = root .. "/main.typ"
				if vim.uv.fs_stat(main_file) then
					client:exec_cmd({
						title = "Pin Main File",
						command = "tinymist.pinMain",
						arguments = { main_file },
					}, { bufnr = bufnr })
				end
			end
		end,
	})
	-- }}}

	-- cssls {{{2
	vim.lsp.config("cssls", {
		settings = {
			css = {
				lint = {
					unknownAtRules = "ignore",
				},
			},
			scss = {
				lint = {
					unknownAtRules = "ignore",
				},
			},
			less = {
				lint = {
					unknownAtRules = "ignore",
				},
			},
		},
	})
	-- }}}

	-- }}}

	-- Enable LSP servers {{{1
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
	-- }}}

	-- conform.nvim {{{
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
	-- }}}

	-- Mappings {{{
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
	h.nm("<leader>lfe", "<cmd>FormatEnable!<cr>", "Enable formatting (buffer)")
	h.nm("<leader>lfd", "<cmd>FormatDisable!<cr>", "Disable formatting (buffer)")

	h.nm("<leader>F", function()
		require("conform").format({ bufnr = vim.api.nvim_get_current_buf() })
	end, "Format the buffer")
	h.nm("<leader>x", function()
		MiniExtra.pickers.diagnostic()
	end, "Diagnostics picker")
	h.nm("<leader>X", vim.diagnostic.setloclist, "Diagnostics loclist")

	local lsp = vim.lsp

	h.nm("<leader>lh", function()
		local filter = { bufnr = 0 }
		lsp.inlay_hint.enable(not lsp.inlay_hint.is_enabled(filter), filter)
	end, "Toggle inlay hints")

	h.nm("K", function()
		lsp.buf.hover()
	end, "LSP hover")

	h.nm("<leader>d", function()
		vim.diagnostic.open_float(nil, { focusable = true })
	end, "Diagnostics float")

	h.nm("<leader>la", function()
		lsp.buf.code_action()
	end, "Code action")

	h.nm("<leader>ln", function()
		lsp.buf.rename()
	end, "Rename symbol")

	h.nm("<leader>lr", function()
		MiniExtra.pickers.lsp({ scope = "references" })
	end, "List references")

	h.nm("gd", function()
		lsp.buf.definition()
	end, "Go to definition")

	h.nm("gD", function()
		lsp.buf.declaration()
	end, "Go to Declaration")

	h.nm("<leader>lR", "<cmd>lsp restart<cr>", "Restart LSP")
	h.nm("<leader>li", "<cmd>checkhealth vim.lsp<cr>", "Get LSP info")
	h.nm("<leader>lp", "<cmd>lsp stop<cr>", "Stop LSP")
	h.nm("<leader>ls", "<cmd>lsp start<cr>", "Start LSP")
	-- }}}

	-- Show code actions bulb {{{
	require("nvim-lightbulb").setup({
		autocmd = { enabled = true },
		sign = { enabled = false, text = "" },
		virtual_text = { enabled = true, text = "" },
	})
	-- }}}
end)
-- vim: fdm=marker fdl=0
