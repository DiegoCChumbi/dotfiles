require("mason").setup()

require("mason-tool-installer").setup({
	ensure_installed = {
		"clangd",
		"gopls",
		"basedpyright",
		"ruff",
		"vtsls",
		"jdtls",
		"lua-language-server",
		"clang-format",
		"gofumpt",
		"goimports",
		"prettierd",
		"prettier",
		"google-java-format",
		"stylua",
		"shfmt",
	},
	auto_update = false,
	run_on_start = true,
})

vim.diagnostic.config({
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	virtual_text = {
		prefix = "●",
		source = "if_many",
	},
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = MiniIcons.get("lsp", "error") or "",
			[vim.diagnostic.severity.WARN] = MiniIcons.get("lsp", "warn") or "",
			[vim.diagnostic.severity.HINT] = MiniIcons.get("lsp", "hint") or "",
			[vim.diagnostic.severity.INFO] = MiniIcons.get("lsp", "info") or "",
		},
	},
})

local capabilities = require("blink.cmp").get_lsp_capabilities({
	workspace = {
		fileOperations = {
			didRename = true,
			willRename = true,
		},
	},
})

vim.lsp.config("*", {
	capabilities = capabilities,
})

vim.lsp.enable({
	"clangd",
	"gopls",
	"basedpyright",
	"ruff",
	"vtsls",
	"jdtls",
	"lua_ls",
})
