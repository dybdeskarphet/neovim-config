if not Config.ai_enabled() then
	return
end

Config.later(function()
	local ai = Config.opts.ai

	-- Adapters {{{
	local acp = {}
	if ai.agy then
		acp.agy = function()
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
		end
	end

	if ai.claude_code then
		acp.claude_code = function()
			return require("codecompanion.adapters").extend("claude_code", {
				commands = {
					default = { "claude-agent-acp" },
				},
			})
		end
	end

	local http = {}
	if ai.copilot then
		http.copilot = function()
			return require("codecompanion.adapters").extend("copilot", {})
		end
	end
	-- }}}

	-- Interactions {{{
	local chat_adapter = ai.agy and "agy" or (ai.claude_code and "claude_code" or "copilot")
	local inline_adapter = ai.copilot and "copilot" or chat_adapter
	-- }}}

	require("codecompanion").setup({
		adapters = {
			acp = acp,
			http = http,
		},

		interactions = {
			chat = {
				adapter = chat_adapter,
			},
			inline = {
				adapter = inline_adapter,
			},
		},

		-- Display {{{
		display = {
			diff = {
				provider = "mini_diff",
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
	vim.keymap.set({ "n", "v" }, "<leader>ai", "<cmd>CodeCompanion<cr>", {
		noremap = true,
		desc = inline_adapter == "copilot" and "AI inline prompt (Copilot)" or "AI inline prompt",
	})
	-- }}}
end)

-- vim: fdm=marker fdl=0
