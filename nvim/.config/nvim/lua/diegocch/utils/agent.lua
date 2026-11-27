local M = {}

local lang_aliases = {
	python = "py",
	javascript = "js",
	typescript = "ts",
	typescriptreact = "tsx",
	javascriptreact = "jsx",
	markdown = "md",
	sh = "bash",
}

local function notify(msg)
	vim.notify(msg, vim.log.levels.INFO, { title = "Agent Context" })
end

function M.copy_relative_path()
	local path = vim.fn.expand("%:.")
	local line = vim.fn.line(".")
	local text = string.format("%s#L%d", path, line)
	vim.fn.setreg("+", text)
	notify("Copied: " .. text)
end

function M.copy_absolute_path()
	local path = vim.fn.expand("%:p")
	local line = vim.fn.line(".")
	local text = string.format("%s#L%d", path, line)
	vim.fn.setreg("+", text)
	notify("Copied: " .. text)
end

function M.copy_visual_block()
	local start_pos = vim.fn.getpos("v")
	local end_pos = vim.fn.getpos(".")
	local start_line = math.min(start_pos[2], end_pos[2])
	local end_line = math.max(start_pos[2], end_pos[2])

	local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
	local relpath = vim.fn.expand("%:.")
	local ft = vim.bo.filetype
	local lang = lang_aliases[ft] or ft
	local line_attr = start_line == end_line and tostring(start_line) or string.format("%d-%d", start_line, end_line)

	local header = string.format('```%s filename="%s" line=%s', lang, relpath, line_attr)
	local block = header .. "\n" .. table.concat(lines, "\n") .. "\n```"

	vim.fn.setreg("+", block)
	vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
	notify(string.format("Copied %s (%s)", relpath, line_attr))
end

function M.open_manifest()
	local manifests = { "package.json", "pyproject.toml", "go.mod", "pom.xml", "CMakeLists.txt" }
	local root = vim.fs.root(0, manifests)
	if not root then
		vim.notify("No project manifest found", vim.log.levels.WARN)
		return
	end

	local target
	for _, name in ipairs(manifests) do
		local candidate = root .. "/" .. name
		if vim.uv.fs_stat(candidate) then
			target = candidate
			break
		end
	end

	if not target then
		vim.notify("No project manifest found", vim.log.levels.WARN)
		return
	end

	local width = math.floor(vim.o.columns * 0.8)
	local height = math.floor(vim.o.lines * 0.8)
	local row = math.floor((vim.o.lines - height) / 2)
	local col = math.floor((vim.o.columns - width) / 2)

	local buf = vim.fn.bufadd(target)
	vim.fn.bufload(buf)
	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = row,
		col = col,
		style = "minimal",
		border = "rounded",
		title = " " .. vim.fn.fnamemodify(target, ":t") .. " ",
		title_pos = "center",
	})

	local close = function()
		if vim.api.nvim_win_is_valid(win) then
			vim.api.nvim_win_close(win, true)
		end
	end

	vim.keymap.set("n", "q", close, { buffer = buf, silent = true })
	vim.keymap.set("n", "<Esc>", close, { buffer = buf, silent = true })
end

return M
