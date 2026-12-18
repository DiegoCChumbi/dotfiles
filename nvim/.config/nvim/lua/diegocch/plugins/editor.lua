require("oil").setup({
	default_file_explorer = true,
	columns = {
		"icon",
		"permissions",
		"size",
		"mtime",
	},
	view_options = {
		show_hidden = true,
	},
	win_options = {
		cursorline = true,
		signcolumn = "yes:2",
	},
	float = {
		padding = 4,
		max_width = 0.8,
		max_height = 0.75,
		border = "rounded",
		preview_split = "right",
	},
	confirmation = {
		border = "rounded",
	},
	progress = {
		border = "rounded",
	},
	keymaps_help = {
		border = "rounded",
	},
	lsp_file_methods = {
		enabled = true,
		autosave_changes = true,
	},
	keymaps = {
		["l"] = { "actions.select", mode = "n" },
		["h"] = { "actions.parent", mode = "n" },
		["q"] = { "actions.close", mode = "n" },
	},
})

vim.api.nvim_create_autocmd("User", {
	pattern = "OilActionsPost",
	group = vim.api.nvim_create_augroup("DiegocchOilRename", { clear = true }),
	callback = function(event)
		if event.data and event.data.actions then
			for _, action in ipairs(event.data.actions) do
				if action.type == "move" then
					Snacks.rename.on_rename_file(action.src_url, action.dest_url)
				end
			end
		end
	end,
})

require("todo-comments").setup()

require("flash").setup()

require("nvim-highlight-colors").setup({
	enable_tailwind = false,
})

if vim.lsp.document_color then
	vim.lsp.document_color.enable(false)
end
