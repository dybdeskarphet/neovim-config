Config.later(function()
	require("codecompanion").setup({
		-- Adapters {{{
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
							session_config_options = {
								model = "gemini-helium",
								thought_level = "high",
							},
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
		-- }}}

		-- Interactions {{{
		interactions = {
			chat = {
				adapter = "agy",
			},
			inline = {
				adapter = "copilot",
			},
		},
		-- }}}

		-- Display {{{
		display = {
			diff = {
				threshold_for_chat = 0,
			},
		},
		-- }}}

		-- Rules {{{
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
		-- }}}
	})

	-- Keybindings {{{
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

-- vim: fdm=marker fdl=0
