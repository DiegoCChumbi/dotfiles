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
