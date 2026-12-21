require("mini.ai").setup({
	custom_textobjects = {
		-- `g` selects the whole buffer (e.g. `dag`, `yig`)
		g = function()
			local to = {
				line = vim.fn.line("$"),
				col = math.max(vim.fn.getline("$"):len(), 1),
			}
			return { from = { line = 1, col = 1 }, to = to, vis_mode = "V" }
		end,
	},
})

require("nvim-surround").setup()
