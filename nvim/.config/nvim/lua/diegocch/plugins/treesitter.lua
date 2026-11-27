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

local ok, ts = pcall(require, "nvim-treesitter")
if ok and ts.install then
	ts.install(parsers)
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("DiegocchTreesitter", { clear = true }),
	callback = function(args)
		local lang = vim.treesitter.language.get_lang(args.match)
		if lang and pcall(vim.treesitter.start, args.buf, lang) then
			vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})
