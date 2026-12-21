-- Minimal config used when Neovim is embedded in VS Code (vim.g.vscode).
vim.g.mapleader = " "
vim.keymap.set("i", "jj", "<Esc>")
vim.opt.clipboard = "unnamedplus"
vim.opt.timeoutlen = 500
vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.pack.add({
	"https://github.com/nvim-mini/mini.ai",
	"https://github.com/kylechui/nvim-surround",
	"https://github.com/folke/flash.nvim",
}, { confirm = false })

require("diegocch.plugins.textobjects")

local set = vim.keymap.set
set({ "n", "x", "o" }, "s", function() require("flash").jump() end, { desc = "Flash Jump" })
set("o", "r", function() require("flash").remote() end, { desc = "Remote Flash" })
set("c", "<c-s>", function() require("flash").toggle() end, { desc = "Toggle Flash Search" })

local function notify(cmd, arg)
	local a = arg and (", " .. vim.inspect(arg)) or ""
	return "<Cmd>call VSCodeNotify(" .. vim.inspect(cmd) .. a .. ")<CR>"
end

set("n", "<Esc>", ":nohlsearch<CR>", { silent = true })
set("n", "<leader>e", notify("workbench.files.action.focusFilesExplorer"))
set("n", "<leader>ff", notify("workbench.action.quickOpen"))
set("n", "<leader>fg", notify("workbench.action.findInFiles"))
set("n", "<leader>fr", notify("workbench.action.openRecent"))
set("n", "<leader>g", notify("workbench.action.tasks.runTask", "LazyGit"))
set("n", "<C-h>", notify("workbench.action.navigateLeft"))
set("n", "<C-l>", notify("workbench.action.navigateRight"))
set("n", "<C-j>", notify("workbench.action.navigateDown"))
set("n", "<C-k>", notify("workbench.action.navigateUp"))
set("n", "H", notify("workbench.action.previousEditor"))
set("n", "L", notify("workbench.action.nextEditor"))
