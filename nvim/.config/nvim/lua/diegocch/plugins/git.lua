require("gitsigns").setup()
require("gitblame").setup({
	enabled = true,
	message_template = "  <author> • <date> • <summary>",
	date_format = "%r",
	virtual_text_column = 1,
})
require("mini.diff").setup()
require("codediff").setup({
	diff = {
		compact = false,
		compact_context_lines = 8,
		compact_sync_folds = true,
	},
	explorer = {
		width = 50,
		view_mode = "tree",
		auto_open_on_cursor = true,
		line_stats = {
			enabled = true,
		},
	},
	keymaps = {
		view = {
			toggle_explorer = "<leader>e",
			focus_explorer = "<leader>b",
		},
	},
})
require("gitlinker").setup()
