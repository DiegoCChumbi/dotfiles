return {
	settings = {
		Lua = {
			runtime = {
				version = "LuaJIT",
			},
			workspace = {
				checkThirdParty = false,
				library = {
					vim.env.VIMRUNTIME,
				},
			},
			hint = {
				enable = true,
				paramName = "All",
				paramType = true,
			},
			diagnostics = {
				disable = { "missing-fields" },
			},
		},
	},
}
