require("cyberdream").setup({
	transparent = true,
	highlights = {
		FloatBorder = { fg = "#5ea1ff", bg = "NONE" },
		FloatTitle = { fg = "#5ef1ff", bg = "NONE", bold = true },
	},
})
vim.cmd.colorscheme("cyberdream")

require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

Diegocch.tabline.setup()

require("tiny-cmdline").setup({
	position = {
		y = "20%",
	},
})

local root_markers = { ".git", "lua", "package.json", "Makefile", "Cargo.toml", "go.mod", "pyproject.toml" }

local function project_root()
	local root = vim.fs.root(0, root_markers)
	if not root or root == vim.fn.getcwd() then
		return ""
	end
	return "󱉭 " .. vim.fn.fnamemodify(root, ":t")
end

local function macro_recording()
	local reg = vim.fn.reg_recording()
	if reg == "" then
		return ""
	end
	return "Recording @" .. reg
end

require("lualine").setup({
	options = {
		theme = "auto",
		globalstatus = true,
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "branch" },
		lualine_c = {
			project_root,
			{ "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
			{ "filename", path = 1 },
		},
		lualine_x = { macro_recording, "diagnostics", "diff" },
		lualine_y = { "progress" },
		lualine_z = { "location" },
	},
})

vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
	group = vim.api.nvim_create_augroup("DiegocchLualineMacro", { clear = true }),
	callback = function()
		require("lualine").refresh()
	end,
})

require("incline").setup({
	hide = {
		cursorline = true,
	},
	render = function(props)
		local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
		if filename == "" then
			filename = "[No Name]"
		end
		local ft_icon, ft_color = require("nvim-web-devicons").get_icon_color(filename)
		local modified = vim.bo[props.buf].modified
		return {
			ft_icon and { " ", ft_icon, " ", guifg = ft_color } or "",
			" ",
			{ filename, gui = modified and "bold,italic" or "bold" },
			modified and " [+]" or "",
			" ",
		}
	end,
})

require("snacks").setup({
	notifier = { enabled = true },
	indent = { enabled = true },
	statuscolumn = { enabled = true },
	words = { enabled = true },
	scroll = { enabled = false },
	picker = { enabled = true },
	lazygit = {
		enabled = true,
		win = {
			border = "rounded",
			wo = {
				winhighlight = "FloatBorder:WarningMsg",
			},
		},
	},
})

require("which-key").setup({
	preset = "helix",
	win = {
		border = "rounded",
	},
	spec = {
		{ "<leader>b", group = "Buffers" },
		{ "<leader>c", group = "Code / Agent" },
		{ "<leader>d", group = "Diff / Delete" },
		{ "<leader>f", group = "Find / Format" },
		{ "<leader>g", group = "Git" },
		{ "<leader>r", group = "Grep" },
		{ "<leader>s", group = "Splits / Windows" },
		{ "<leader>y", group = "Yank Path" },
	},
})
