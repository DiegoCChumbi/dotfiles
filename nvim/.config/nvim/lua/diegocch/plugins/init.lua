vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("DiegocchPackChanged", { clear = true }),
	callback = function(ev)
		local name = ev.data and ev.data.spec and ev.data.spec.name
		local kind = ev.data and ev.data.kind
		if name == "nvim-treesitter" and (kind == "install" or kind == "update") and vim.fn.executable("tree-sitter") == 1 then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({
	"https://github.com/scottmckendry/cyberdream.nvim",
	"https://github.com/nvim-mini/mini.icons",
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/b0o/incline.nvim",
	"https://github.com/folke/snacks.nvim",
	"https://github.com/folke/which-key.nvim",
	"https://github.com/rachartier/tiny-cmdline.nvim",
	"https://github.com/stevearc/oil.nvim",
	"https://github.com/folke/flash.nvim",
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	"https://github.com/nvim-lua/plenary.nvim",
	"https://github.com/folke/todo-comments.nvim",
	"https://github.com/brenoprata10/nvim-highlight-colors",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
	"https://github.com/neovim/nvim-lspconfig",
	{ src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1") },
	"https://github.com/nvim-mini/mini.pairs",
	"https://github.com/nvim-mini/mini.ai",
	"https://github.com/kylechui/nvim-surround",
	"https://github.com/stevearc/conform.nvim",
	"https://github.com/lewis6991/gitsigns.nvim",
	"https://github.com/f-person/git-blame.nvim",
	{ src = "https://github.com/craftzdog/mini.diff", version = "feat/grouping" },
	"https://github.com/esmuellert/codediff.nvim",
	"https://github.com/linrongbin16/gitlinker.nvim",
}, { confirm = false })

require("diegocch.plugins.ui")
require("diegocch.plugins.editor")
require("diegocch.plugins.textobjects")
require("diegocch.plugins.treesitter")
require("diegocch.plugins.lsp")
require("diegocch.plugins.completion")
require("diegocch.plugins.formatting")
require("diegocch.plugins.git")
require("diegocch.plugins.keymaps")
