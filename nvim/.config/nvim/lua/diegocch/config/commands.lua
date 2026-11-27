vim.api.nvim_create_user_command("ToggleFormatter", function()
	vim.b.disable_autoformat = not vim.b.disable_autoformat
	local state = vim.b.disable_autoformat and "disabled" or "enabled"
	vim.notify("Format on save " .. state .. " for buffer", vim.log.levels.INFO, { title = "Conform" })
end, { desc = "Toggle format on save for current buffer" })
