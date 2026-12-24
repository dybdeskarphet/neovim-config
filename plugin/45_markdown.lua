Config.later(function()
	local nf = Config.opts.nerd_font
	require("render-markdown").setup({
		file_types = Config.ai_enabled() and { "markdown", "codecompanion" } or { "markdown" },

		-- Heading {{{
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
		-- }}}

		-- Bullet {{{
		bullet = {
			enabled = true,
			icons = nf and { "", "", "", "" } or { "*", "-", "+", ">" },
			ordered_icons = function(ctx)
				local value = vim.trim(ctx.value)
				local index = tonumber(value:sub(1, #value - 1))
				return ("%d."):format(index > 1 and index or ctx.index)
			end,
			left_pad = 0,
			right_pad = 0,
			highlight = "RenderMarkdownBullet",
		},
		-- }}}

		-- Checkbox {{{
		checkbox = {
			enabled = true,
			position = "inline",
			unchecked = {
				icon = nf and "󰄱 " or "[ ] ",
				highlight = "RenderMarkdownUnchecked",
				scope_highlight = nil,
			},
			checked = {
				icon = nf and "󰱒 " or "[x] ",
				highlight = "RenderMarkdownChecked",
			},
			custom = {
				todo = {
					raw = "[-]",
					rendered = nf and "󰥔 " or "[-] ",
					highlight = "String",
					scope_highlight = nil,
				},
				none = {
					raw = "[?]",
					rendered = nf and "󰟢 " or "[?] ",
					highlight = "MinBlue",
					scope_highlight = nil,
				},
			},
		},
		-- }}}

		-- LaTeX {{{
		latex = {
			enabled = true,
			render_modes = false,
			converter = { "utftex", "latex2text" },
			highlight = "RenderMarkdownMath",
			position = "center",
			top_pad = 0,
			bottom_pad = 0,
		},
		-- }}}

		-- Code {{{
		code = {
			border = "thin",
		},
		-- }}}
	})
end)

-- vim: fdm=marker fdl=0
