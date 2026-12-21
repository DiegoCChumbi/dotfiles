local parsers = {
	"c",
	"cpp",
	"cmake",
	"go",
	"gomod",
	"gosum",
	"python",
	"typescript",
	"tsx",
	"javascript",
	"jsdoc",
	"java",
	"lua",
	"luadoc",
	"luap",
	"vim",
	"vimdoc",
	"query",
	"bash",
	"json",
	"yaml",
	"toml",
	"xml",
	"sql",
	"html",
	"css",
	"markdown",
	"markdown_inline",
	"regex",
	"diff",
	"gitignore",
	"printf",
}

-- nvim-treesitter (main) compiles parsers: needs the tree-sitter CLI and a C compiler.
-- Without them, fall back to the parsers bundled with Neovim (c, lua, vim, vimdoc, query, markdown).
local can_build = vim.fn.executable("tree-sitter") == 1
	and (vim.fn.executable("gcc") == 1 or vim.fn.executable("cc") == 1 or vim.fn.executable("clang") == 1
		or vim.fn.executable("zig") == 1 or vim.fn.executable("cl") == 1)

local ok, ts = pcall(require, "nvim-treesitter")
if can_build and ok and ts.install then
	ts.install(parsers)
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("DiegocchTreesitter", { clear = true }),
	callback = function(args)
		local name = vim.api.nvim_buf_get_name(args.buf)
		if vim.bo[args.buf].buftype ~= "" or name:match("^codediff://") then
			if vim.wo.foldexpr == "v:lua.vim.treesitter.foldexpr()" then
				vim.wo.foldmethod = "manual"
				vim.wo.foldexpr = "0"
			end
			return
		end
		local lang = vim.treesitter.language.get_lang(args.match)
		if lang and pcall(vim.treesitter.start, args.buf, lang) then
			vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			vim.wo.foldmethod = "expr"
			vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
		end
	end,
})
