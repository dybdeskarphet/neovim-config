return {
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
}
