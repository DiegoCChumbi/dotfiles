-- Floating terminal plus Playwright runner (sends the command to the shell, like VS Code).
-- Mirrors the VS Code extension "vscode-playwright-test-runner":
--   cd <nearest package.json> && npx playwright test <file> -g "<describe> <test>"
local M = {}

local TEST_CALLEES = {
	["test"] = true,
	["it"] = true,
	["test.only"] = true,
	["it.only"] = true,
	["test.skip"] = true,
	["test.fixme"] = true,
	["test.fail"] = true,
	["test.slow"] = true,
}

local function callee_kind(callee)
	if TEST_CALLEES[callee] then
		return "test"
	end
	if callee:find("describe", 1, true) then
		return "describe"
	end
end

local QUOTES = { ["\""] = true, ["'"] = true, ["`"] = true }

--- Title literal from the text after the call paren; nil when it is not a plain string.
local function literal(text)
	local q = text:match("^%s*(.)")
	if not q or not QUOTES[q] then
		return nil
	end
	local body = text:match("^%s*" .. q .. "(.-)" .. q)
	if body and not (q == "`" and body:find("${", 1, true)) then
		return body
	end
end

--- Title chain (outermost describe first) of the test/describe enclosing the cursor.
--- Plain-text scan by indentation, so it needs no treesitter parser.
local function title_at_cursor(bufnr)
	local row = vim.api.nvim_win_get_cursor(0)[1]
	local lines = vim.api.nvim_buf_get_lines(bufnr, 0, row, false)
	local total = vim.api.nvim_buf_line_count(bufnr)

	local chain, limit = {}, math.huge
	for i = #lines, 1, -1 do
		local line = lines[i]
		local indent = #line:match("^%s*")
		if line:match("%S") and indent < limit then
			local callee, rest = line:match("^%s*([%w_.]+)%s*%((.*)$")
			local kind = callee and callee_kind(callee)
			if kind then
				if rest:match("^%s*$") then
					local nxt = i + 1 <= total and vim.api.nvim_buf_get_lines(bufnr, i, i + 1, false)[1] or ""
					rest = nxt
				end
				local title = literal(rest)
				if title then
					table.insert(chain, 1, title)
					limit = indent
				end
			elseif i < row and line:match("^%s*%}%)?[%s;,]*$") or (i < row and line:match("^%s*%}%s*%)")) then
				-- closing of a sibling block above the cursor: skip its whole body
				limit = indent
			end
		end
	end
	return #chain > 0 and chain or nil
end

M.title_at_cursor = title_at_cursor

local function regex_escape(s)
	return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?{}|\\]", "\\%0"))
end

local state = { win = nil, buf = nil, job = nil, root = nil }

local function hide()
	if state.win and vim.api.nvim_win_is_valid(state.win) then
		vim.api.nvim_win_close(state.win, true)
	end
	state.win = nil
end

-- POSIX shell for the terminal (the command sent by run_nearest is quoted for sh).
-- On Windows a bare "bash" on PATH is often WSL, so look for Git Bash next to git instead.
local function posix_shell()
	local sh = vim.o.shell:gsub("^\"(.*)\"$", "%1")
	if sh:match("[bz]?a?sh%.?e?x?e?$") and not sh:lower():find("system32", 1, true) then
		return sh
	end
	if vim.fn.has("win32") == 1 then
		for dir in vim.fs.parents(vim.fn.exepath("git")) do
			for _, rel in ipairs({ "/bin/bash.exe", "/usr/bin/bash.exe" }) do
				if vim.uv.fs_stat(dir .. rel) then
					return dir .. rel
				end
			end
		end
	end
	local bash = vim.fn.exepath("bash")
	return bash ~= "" and bash or sh
end

local function shell_quote(s)
	return "'" .. s:gsub("'", "'\\''") .. "'"
end

local function alive()
	return state.buf and vim.api.nvim_buf_is_valid(state.buf) and state.job and vim.fn.jobwait({ state.job }, 0)[1] == -1
end

local function float_config()
	local width = math.floor(vim.o.columns * 0.85)
	local height = math.floor(vim.o.lines * 0.8)
	return {
		relative = "editor",
		width = width,
		height = height,
		row = math.floor((vim.o.lines - height) / 2),
		col = math.floor((vim.o.columns - width) / 2),
		style = "minimal",
		border = "rounded",
		title = " terminal ",
		title_pos = "center",
	}
end

--- Show the floating terminal, creating the shell the first time (or after it exited).
local function show()
	if state.win and vim.api.nvim_win_is_valid(state.win) then
		vim.api.nvim_set_current_win(state.win)
		return
	end
	if not alive() then
		if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
			vim.api.nvim_buf_delete(state.buf, { force = true })
		end
		state.buf = vim.api.nvim_create_buf(false, true)
		state.win = vim.api.nvim_open_win(state.buf, true, float_config())
		state.job = vim.fn.jobstart({ posix_shell() }, { term = true })

		local function opts(desc)
			return { buffer = state.buf, silent = true, desc = desc }
		end
		vim.keymap.set("n", "q", hide, opts("Hide terminal"))
		vim.keymap.set("n", "<Esc>", hide, opts("Hide terminal"))
		vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], opts("Terminal normal mode"))
	else
		state.win = vim.api.nvim_open_win(state.buf, true, float_config())
		vim.api.nvim_win_set_cursor(state.win, { vim.api.nvim_buf_line_count(state.buf), 0 })
	end
	vim.wo[state.win].wrap = true
	vim.cmd("startinsert")
end

--- Show or hide the floating terminal. Keeps the shell, its history and running jobs.
function M.toggle()
	if state.win and vim.api.nvim_win_is_valid(state.win) then
		hide()
	else
		show()
	end
end

function M.run_nearest()
	local bufnr = vim.api.nvim_get_current_buf()
	local file = vim.api.nvim_buf_get_name(bufnr)
	if not file:match("%.[jt]sx?$") then
		vim.notify("Not a JS/TS test file", vim.log.levels.WARN, { title = "Playwright" })
		return
	end

	local root = vim.fs.root(file, "package.json")
	if not root then
		vim.notify("No package.json found above " .. file, vim.log.levels.ERROR, { title = "Playwright" })
		return
	end

	local chain = title_at_cursor(bufnr)
	if not chain then
		vim.notify("No test() or describe() under cursor", vim.log.levels.WARN, { title = "Playwright" })
		return
	end

	if vim.bo[bufnr].modified then
		vim.cmd("silent write")
	end

	local rel = vim.fs.normalize(file):sub(#vim.fs.normalize(root) + 2)
	-- Playwright does not join title parts with a plain space, so match the parts in order.
	local grep = table.concat(vim.tbl_map(regex_escape, chain), ".*")
	local line = string.format(
		"cd %s && npx playwright test %s -g %s",
		shell_quote(vim.fs.normalize(root)),
		shell_quote(rel),
		shell_quote(grep)
	)

	state.root = root
	show()
	vim.fn.chansend(state.job, line .. "\n")
end

--- Report folder declared in playwright.config.* (html reporter outputFolder), if any.
local function report_folder(root)
	for _, name in ipairs({ "playwright.config.ts", "playwright.config.js", "playwright.config.mjs" }) do
		local path = root .. "/" .. name
		if vim.uv.fs_stat(path) then
			local text = table.concat(vim.fn.readfile(path), "\n")
			return text:match("outputFolder%s*:%s*['\"]([^'\"]+)['\"]")
		end
	end
end

--- Open the HTML report of the last run (or of the project of the current file).
function M.show_report()
	local root = state.root
	if not root then
		local file = vim.api.nvim_buf_get_name(0)
		root = file ~= "" and vim.fs.root(file, "package.json") or nil
	end
	if not root then
		vim.notify("No Playwright project found", vim.log.levels.WARN, { title = "Playwright" })
		return
	end
	root = vim.fs.normalize(root)

	local line = "cd " .. shell_quote(root) .. " && npx playwright show-report"
	local folder = report_folder(root)
	if folder then
		line = line .. " " .. shell_quote(folder)
	end

	show()
	vim.fn.chansend(state.job, line .. "\n")
end

return M
