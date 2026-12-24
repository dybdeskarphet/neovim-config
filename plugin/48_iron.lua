Config.later(function()
	-- SQL helpers {{{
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
	-- }}}

	-- iron.nvim {{{
	local iron = require("iron.core")
	local common = require("iron.fts.common")

	local repl_definition = {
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
	}

	if Config.opts.python_repl then
		repl_definition.python = {
			command = { "uv", "run", "ipython", "--no-autoindent" },
			format = common.bracketed_paste_python,
			block_dividers = { "# %%", "#%%" },
			env = { PYTHON_BASIC_REPL = "1" },
		}
	end

	iron.setup({
		config = {
			scratch_repl = true,
			repl_definition = repl_definition,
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
	-- }}}

	-- Keybindings {{{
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
end)

-- vim: fdm=marker fdl=0
