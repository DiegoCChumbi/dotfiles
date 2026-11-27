local M = {}

local function get_hl_color(group, attr)
	local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
	if hl and hl[attr] then
		return string.format("#%06x", hl[attr])
	end
	return nil
end

function M.setup_highlights()
	local accent = get_hl_color("Function", "fg") or "#5eff6c"
	local fg_dim = get_hl_color("Comment", "fg") or "#7b8496"
	local bg_inactive = get_hl_color("CursorLine", "bg") or "#1e2124"

	vim.api.nvim_set_hl(0, "TabLineActive", { fg = accent, bold = true })
	vim.api.nvim_set_hl(0, "TabLineInactive", { fg = fg_dim, bg = bg_inactive })
	vim.api.nvim_set_hl(0, "TabLineActiveSep", { fg = accent, bg = "NONE" })
	vim.api.nvim_set_hl(0, "TabLineInactiveSep", { fg = bg_inactive, bg = "NONE" })
	vim.api.nvim_set_hl(0, "TabLineFill", { bg = "NONE" })
end

local function truncate_left(str, max_len)
	if vim.fn.strchars(str) <= max_len then
		return str
	end
	return "…" .. vim.fn.strcharpart(str, vim.fn.strchars(str) - (max_len - 3))
end

local function truncate_right(str, max_len)
	if vim.fn.strchars(str) <= max_len then
		return str
	end
	return vim.fn.strcharpart(str, 0, max_len - 3) .. "…"
end

local function tab_label(tabnr)
	local winid = vim.api.nvim_tabpage_get_win(tabnr)
	local bufnr = vim.api.nvim_win_get_buf(winid)
	local bufname = vim.api.nvim_buf_get_name(bufnr)
	local buftype = vim.bo[bufnr].buftype
	local filetype = vim.bo[bufnr].filetype
	local modified = vim.bo[bufnr].modified and "[+] " or ""

	if filetype == "oil" then
		local path = bufname:gsub("^oil://", "")
		path = vim.fn.fnamemodify(path, ":~")
		return modified .. truncate_left(path, 20)
	end

	if buftype == "terminal" then
		return modified .. "[Terminal]"
	end

	if bufname == "" then
		return modified .. "[No Name]"
	end

	local filename = vim.fn.fnamemodify(bufname, ":t")
	local icon = ""
	local ok, mini_icons = pcall(require, "mini.icons")
	if ok then
		icon = mini_icons.get("file", filename) .. " "
	end

	return modified .. icon .. truncate_right(filename, 20)
end

function M.render()
	local tabs = vim.api.nvim_list_tabpages()
	if #tabs < 2 then
		return ""
	end

	local current = vim.api.nvim_get_current_tabpage()
	local parts = {}

	for i, tabnr in ipairs(tabs) do
		local is_active = tabnr == current
		local hl = is_active and "%#TabLineActive#" or "%#TabLineInactive#"
		local sep_hl = is_active and "%#TabLineActiveSep#" or "%#TabLineInactiveSep#"
		local label = tab_label(tabnr)
		local pad = string.rep(" ", 3)

		table.insert(parts, string.format("%%%dT%s%s%s%s%s%s", i, sep_hl, hl, pad, label, pad, sep_hl))
	end

	table.insert(parts, "%T%#TabLineFill#")
	return table.concat(parts)
end

function M.setup()
	M.setup_highlights()
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("DiegocchTabline", { clear = true }),
		callback = M.setup_highlights,
	})
	vim.o.showtabline = 1
	vim.o.tabline = "%!v:lua.Diegocch.tabline.render()"
end

return M
