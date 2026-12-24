return {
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
}
