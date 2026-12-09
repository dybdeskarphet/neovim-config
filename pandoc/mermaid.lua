local path = require("pandoc.path")
local system = require("pandoc.system")

local function get_cache_dir()
	local base = os.getenv("XDG_CACHE_HOME")
	if not base or base == "" then
		local home = os.getenv("HOME")
		if home and home ~= "" then
			base = path.join({ home, ".cache" })
		end
	end
	if not base or base == "" then
		return nil
	end
	local dir = path.join({ base, "pandoc-mermaid" })
	pcall(system.make_directory, dir, true)
	return dir
end

local function read_file(filepath)
	local f = io.open(filepath, "rb")
	if not f then
		return nil
	end
	local data = f:read("*a")
	f:close()
	return data
end

local function write_file(filepath, data)
	local tmp = filepath .. ".tmp"
	local f = io.open(tmp, "wb")
	if not f then
		return false
	end
	f:write(data)
	f:close()
	os.rename(tmp, filepath)
	return true
end

local function target_format()
	if FORMAT:match("typst") or FORMAT:match("latex") or FORMAT:match("beamer") or FORMAT:match("context") then
		return "pdf", "application/pdf"
	end
	return "svg", "image/svg+xml"
end

function CodeBlock(el)
	if not el.classes:includes("mermaid") then
		return nil
	end
	if el.text:match("^%s*$") then
		return nil
	end

	local ext, mimetype = target_format()
	local theme = el.attributes.theme
	local hash = pandoc.sha1(ext .. "\0" .. (theme or "") .. "\0" .. el.text)
	local fname = "mermaid-" .. hash .. "." .. ext
	local cache_dir = get_cache_dir()
	local cache_path = cache_dir and path.join({ cache_dir, fname }) or nil

	local data = cache_path and read_file(cache_path) or nil
	if not data or #data == 0 then
		local args = { "-q", "-i", "-", "-o", "-", "-e", ext }
		if theme and theme ~= "" then
			table.insert(args, "-t")
			table.insert(args, theme)
		end
		if ext == "svg" then
			table.insert(args, "-b")
			table.insert(args, "transparent")
		end

		local ok, result = pcall(pandoc.pipe, "mmdc", args, el.text)
		if not ok or not result or #result == 0 then
			pandoc.log.warn("mermaid filter failed: " .. tostring(result))
			return nil
		end
		data = result
		if cache_path then
			write_file(cache_path, data)
		end
	end

	pandoc.mediabag.insert(fname, mimetype, data)

	local caption = el.attributes.caption
	local attr = pandoc.Attr(el.identifier, {}, {})
	for k, v in pairs(el.attributes) do
		if k ~= "caption" and k ~= "theme" then
			attr.attributes[k] = v
		end
	end

	local caption_blocks = caption and caption ~= "" and pandoc.read(caption, "markdown").blocks or nil
	local alt = {}
	if caption_blocks and #caption_blocks > 0 and caption_blocks[1].content then
		alt = caption_blocks[1].content
	end

	local img = pandoc.Image(alt, fname, "", attr)
	if caption_blocks and #caption_blocks > 0 then
		return pandoc.Figure(pandoc.Plain({ img }), { long = caption_blocks })
	end
	return pandoc.Para({ img })
end
