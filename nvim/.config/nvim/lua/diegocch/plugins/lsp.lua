require("mason").setup()

-- Languages enabled on this machine. Override per machine with a gitignored
-- lua/diegocch/machine.lua returning e.g. { langs = { "ts", "lua" } }.
local all_langs = {
	c = { servers = { "clangd" }, tools = { "clangd", "clang-format" } },
	go = { servers = { "gopls" }, tools = { "gopls", "gofumpt", "goimports" } },
	python = { servers = { "basedpyright", "ruff" }, tools = { "basedpyright", "ruff" } },
	ts = { servers = { "vtsls" }, tools = { "vtsls", "prettierd", "prettier" } },
	java = { servers = { "jdtls" }, tools = { "jdtls", "google-java-format" } },
	lua = { servers = { "lua_ls" }, tools = { "lua-language-server", "stylua" } },
	sh = { servers = {}, tools = { "shfmt" } },
}

local machine = select(2, pcall(require, "diegocch.machine"))
local langs = type(machine) == "table" and machine.langs or vim.tbl_keys(all_langs)

local ensure, servers = {}, {}
for _, lang in ipairs(langs) do
	local def = all_langs[lang]
	if def then
		vim.list_extend(ensure, def.tools)
		vim.list_extend(servers, def.servers)
	end
end

require("mason-tool-installer").setup({
	ensure_installed = ensure,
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

vim.lsp.enable(servers)
