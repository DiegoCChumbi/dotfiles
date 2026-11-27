return {
	cmd = {
		"clangd",
		"--header-insertion=iwyu",
		"--completion-style=detailed",
	},
	init_options = {
		fallbackFlags = { "-std=c++20" },
	},
	settings = {
		clangd = {
			InlayHints = {
				Enabled = true,
				ParameterNames = true,
				DeducedTypes = true,
			},
		},
	},
}
