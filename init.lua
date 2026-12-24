_G.Config = _G.Config or {}

local default_opts = {
	browser = "brave --new-window",
	pdf_viewer = "zathura",
	latex_compiler = "latexrun",
	python_repl = true,
	ai = {
		agy = true,
		claude_code = true,
		copilot = true,
	},
	nixd = {
		flake = "(builtins.getFlake (toString ./.))",
		system = "x86_64-linux",
		hostname = "nixos",
		home_manager = true,
	},
	locale = {
		spelllang = "tr",
	},
	nerd_font = true,
	ascii_header = [[                            ▄
    █     ▄▄█   ▄▀█▄       ▄▀              ▄█
█   █  ▄▄▀  ▀  █▀ █ ▀▄ █   █   ▀█▀▀   █▄  ▄▀█
█▀▄  █   █▀  █ █     █  █ ▄▀    █     █ ▀█  █
▀  ▀▄█ ▄█▄▄▀▀▀  ▀▄▄▄▀    ▀█   ▄▄█▀▀▀▀  █   █
     ▀                    ▀            ▀]],
	pandoc = {
		typst_metadata = "",
		mermaid_filter = "",
	},
}

Config.opts = vim.tbl_deep_extend("keep", Config.opts or {}, default_opts)

---@return boolean
function Config.ai_enabled()
	local ai = Config.opts.ai
	return ai.agy or ai.claude_code or ai.copilot
end

---@param callback function
function Config.later(callback)
	require("mini.misc").safely("later", callback)
end

---@param key string
---@param command string|function
---@param desc string
function Config.nm(key, command, desc)
	vim.keymap.set("n", key, command, { noremap = true, desc = desc })
end

---@param key string
---@param command string|function
---@param desc string
function Config.im(key, command, desc)
	vim.keymap.set("i", key, command, { noremap = true, desc = desc })
end

---@param key string
---@param command string|function
---@param desc string
function Config.vm(key, command, desc)
	vim.keymap.set("v", key, command, { noremap = true, desc = desc })
end

---@param key string
---@param command string|function
---@param desc string
function Config.tm(key, command, desc)
	vim.keymap.set("t", key, command, { noremap = true, desc = desc })
end

---@param date_str string YYYY-MM-DD
---@return integer
function Config.to_epoch(date_str)
	local year, month, day = date_str:match("(%d+)-(%d+)-(%d+)")
	return os.time({
		year = tonumber(year),
		month = tonumber(month),
		day = tonumber(day),
		hour = 0,
		min = 0,
		sec = 0,
	})
end
