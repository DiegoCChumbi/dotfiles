local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

autocmd("TextYankPost", {
	group = augroup("DiegocchHighlightYank", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})

local cursorline_group = augroup("DiegocchActiveCursorline", { clear = true })
autocmd({ "WinEnter", "BufEnter" }, {
	group = cursorline_group,
	callback = function()
		vim.wo.cursorline = true
	end,
})
autocmd("WinLeave", {
	group = cursorline_group,
	callback = function()
		vim.wo.cursorline = false
	end,
})

autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
	group = augroup("DiegocchAutoRead", { clear = true }),
	callback = function()
		if vim.fn.mode() ~= "c" and vim.bo.buftype == "" then
			vim.cmd("silent! checktime")
		end
	end,
})
