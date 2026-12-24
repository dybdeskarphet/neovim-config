later(function()
	-- Initialize plugins {{{
	add({
		gh("nvim-lua/plenary.nvim"),
		gh("nvim-treesitter/nvim-treesitter"),
		gh("olimorris/codecompanion.nvim"),
	})
	-- }}}

	-- codecompanion.nvim {{{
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
	-- }}}

	-- Keybindings {{{
	nm("<leader>ac", "<cmd>CodeCompanionChat Toggle<cr>", "Toggle AI chat")
	nm("<leader>aa", "<cmd>CodeCompanionActions<cr>", "AI actions")
	vm("<leader>aa", "<cmd>CodeCompanionActions<cr>", "AI actions")
	vm("<leader>aA", "<cmd>CodeCompanionChat Add<cr>", "Add selection to AI chat")
	map({ "n", "v" }, "<leader>ai", "<cmd>CodeCompanion<cr>", { noremap = true, desc = "AI inline prompt (Copilot)" })
	-- }}}
end)

-- vim: fdm=marker fdl=0
