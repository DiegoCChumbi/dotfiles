local map = vim.keymap.set

map("i", "jj", "<Esc>", { desc = "Exit insert mode" })
map("n", "ZR", "<cmd>restart<cr>", { desc = "Restart Neovim" })

map("n", "x", '"_x', { desc = "Delete char without yanking" })
map("n", "dw", 'vb"_d', { desc = "Delete word backwards without yanking" })

map({ "n", "v" }, "<leader>d", '"_d', { desc = "Delete without yanking" })
map({ "n", "v" }, "<leader>c", '"_c', { desc = "Change without yanking" })
map("n", "<leader>p", '"_p', { desc = "Paste without yanking" })
map("x", "<leader>p", '"_dP', { desc = "Paste over selection without yanking" })

map("n", "+", "<C-a>", { desc = "Increment number" })
map("n", "-", "<C-x>", { desc = "Decrement number" })
map("n", "<C-a>", "gg<S-v>G", { desc = "Select all" })

map("n", "te", "<cmd>tabedit<cr>", { desc = "New tab" })
map("n", "<Tab>", "<cmd>tabnext<cr>", { desc = "Next tab" })
map("n", "<S-Tab>", "<cmd>tabprevious<cr>", { desc = "Previous tab" })
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })

map("n", "<leader>ss", "<cmd>split<cr>", { desc = "Horizontal split" })
map("n", "<leader>sv", "<cmd>vsplit<cr>", { desc = "Vertical split" })
map("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Move to bottom window" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to top window" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })
map("n", "<leader>sh", "<C-w>h", { desc = "Move to left window" })
map("n", "<leader>sj", "<C-w>j", { desc = "Move to bottom window" })
map("n", "<leader>sk", "<C-w>k", { desc = "Move to top window" })
map("n", "<leader>sl", "<C-w>l", { desc = "Move to right window" })

map("n", "<C-m>", "<C-i>", { desc = "Jump forward in jumplist" })
map({ "n", "x", "o" }, "[", "{", { nowait = true, desc = "Previous blank line" })
map({ "n", "x", "o" }, "]", "}", { nowait = true, desc = "Next blank line" })

map("n", "<leader>o", function()
	local row = vim.api.nvim_win_get_cursor(0)[1]
	vim.api.nvim_buf_set_lines(0, row, row, false, { "" })
end, { desc = "Insert blank line below" })

map("n", "<leader>O", function()
	local row = vim.api.nvim_win_get_cursor(0)[1]
	vim.api.nvim_buf_set_lines(0, row - 1, row - 1, false, { "" })
end, { desc = "Insert blank line above" })

map("n", "<leader>bd", function()
	local closed = 0
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if
			vim.api.nvim_buf_is_loaded(buf)
			and vim.bo[buf].buflisted
			and not vim.bo[buf].modified
			and #vim.fn.win_findbuf(buf) == 0
		then
			vim.api.nvim_buf_delete(buf, {})
			closed = closed + 1
		end
	end
	vim.notify(string.format("Closed %d hidden buffer(s)", closed), vim.log.levels.INFO)
end, { desc = "Close hidden unmodified buffers" })

map("n", "<leader>yf", Diegocch.agent.copy_relative_path, { desc = "Copy relative path with line" })
map("n", "<leader>yp", Diegocch.agent.copy_absolute_path, { desc = "Copy absolute path with line" })
map("v", "<leader>cc", Diegocch.agent.copy_visual_block, { desc = "Copy selection as Markdown block" })
map("n", "<leader>j", Diegocch.agent.open_manifest, { desc = "Open project manifest" })

map("n", "<A-r>", Diegocch.playwright.run_nearest, { desc = "Run Playwright test under cursor" })
map({ "n", "t" }, "<A-t>", Diegocch.playwright.toggle, { desc = "Toggle floating terminal" })
map({ "n", "t" }, "<A-o>", Diegocch.playwright.show_report, { desc = "Open Playwright HTML report" })
