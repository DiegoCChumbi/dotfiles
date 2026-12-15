local map = vim.keymap.set

-- Which-key
map("n", "<leader>?", function()
	require("which-key").show({ global = false })
end, { desc = "Buffer local keymaps (which-key)" })

-- Snacks words
map("n", "]]", function()
	Snacks.words.jump(vim.v.count1)
end, { desc = "Next reference" })
map("n", "[[", function()
	Snacks.words.jump(-vim.v.count1)
end, { desc = "Previous reference" })

-- Snacks picker
map("n", "<leader>ff", function()
	Snacks.picker.files({ hidden = true })
end, { desc = "Find files (hidden)" })
map("n", "<leader>rr", function()
	Snacks.picker.grep({ hidden = true })
end, { desc = "Live grep (hidden)" })
map("n", "<leader>;", function()
	Snacks.picker.resume()
end, { desc = "Resume last picker" })
map("n", "<leader>fr", function()
	Snacks.picker.resume()
end, { desc = "Resume last picker" })
map("n", "<leader>fb", function()
	Snacks.picker.buffers()
end, { desc = "List open buffers" })
map("n", "\\\\", function()
	Snacks.picker.buffers()
end, { desc = "List open buffers" })
map("n", "<leader>fd", function()
	Snacks.picker.diagnostics()
end, { desc = "Project diagnostics" })
map("n", "<leader>n", function()
	Snacks.picker.notifications()
end, { desc = "Notification history" })
map("n", "<leader>h", function()
	Snacks.picker.git_diff()
end, { desc = "Git hunks" })

-- Oil
map("n", "<leader>e", function()
	require("oil").open_float()
end, { desc = "Open Oil float" })

-- Flash
map({ "n", "x", "o" }, "s", function()
	require("flash").jump()
end, { desc = "Flash" })
map({ "n", "x", "o" }, "S", function()
	require("flash").treesitter()
end, { desc = "Flash Treesitter" })
map("o", "r", function()
	require("flash").remote()
end, { desc = "Remote Flash" })
map({ "o", "x" }, "R", function()
	require("flash").treesitter_search()
end, { desc = "Treesitter Search" })
map("c", "<C-s>", function()
	require("flash").toggle()
end, { desc = "Toggle Flash Search" })

-- LSP
map("n", "gd", function()
	Snacks.picker.lsp_definitions()
end, { desc = "Go to definition" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "Go to declaration" })
map("n", "gy", function()
	Snacks.picker.lsp_type_definitions()
end, { desc = "Go to type definition" })
map("n", "gr", function()
	Snacks.picker.lsp_references()
end, { desc = "List references" })
map("n", "gI", function()
	local ft = vim.bo.filetype
	if ft == "typescript" or ft == "typescriptreact" or ft == "javascript" or ft == "javascriptreact" then
		vim.lsp.buf_request(0, "workspace/executeCommand", {
			command = "typescript.goToSourceDefinition",
			arguments = {
				vim.uri_from_bufnr(0),
				vim.lsp.util.make_position_params(0, "utf-8").position,
			},
		})
	else
		Snacks.picker.lsp_implementations()
	end
end, { desc = "Go to implementation / TS source definition" })
map("n", "<leader>ci", function()
	Snacks.picker.lsp_incoming_calls()
end, { desc = "Incoming calls" })
map("n", "K", vim.lsp.buf.hover, { desc = "Hover documentation" })
map("n", "gK", vim.lsp.buf.signature_help, { desc = "Signature help" })
map("i", "<C-k>", vim.lsp.buf.signature_help, { desc = "Signature help" })
map("n", "]d", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })
map("n", "[d", function()
	vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Previous diagnostic" })
map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
map("n", "<leader>cr", vim.lsp.buf.rename, { desc = "Rename symbol" })
map("n", "<leader>cR", function()
	Snacks.rename.rename_file()
end, { desc = "Rename file" })
map({ "n", "v" }, "<leader>f", function()
	require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer or selection" })
map("n", "<leader>cl", "<cmd>checkhealth vim.lsp<cr>", { desc = "LSP client info" })

-- Git (Gitsigns & git-blame.nvim)
map("n", "<leader>gt", "<cmd>GitBlameToggle<cr>", { desc = "Toggle inline git blame" })
map("n", "<leader>gb", function()
	require("gitsigns").blame_line()
end, { desc = "Git blame line popup" })
map("n", "<leader>gB", function()
	require("gitsigns").blame()
end, { desc = "Git blame buffer" })
map("n", "<leader>gD", function()
	local ft = vim.bo.filetype
	require("gitsigns").diffthis(nil, nil, function()
		vim.schedule(function()
			for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
				if vim.wo[w].diff then
					vim.wo[w].wrap = true
					local buf = vim.api.nvim_win_get_buf(w)
					if ft ~= "" and vim.bo[buf].filetype ~= ft then
						vim.bo[buf].filetype = ft
						vim.bo[buf].syntax = ft
					end
					if ft ~= "" and not vim.treesitter.highlighter.active[buf] then
						local lang = vim.treesitter.language.get_lang(ft)
						if lang then
							pcall(vim.treesitter.start, buf, lang)
						end
					end
				end
			end
		end)
	end)
end, { desc = "Git diffthis (with wrap)" })
map("n", "<leader>go", function()
	local line = vim.fn.line(".")
	local file = vim.fn.expand("%:p")
	local commit = vim.fn.systemlist({ "git", "blame", "-L", line .. "," .. line, "--porcelain", file })[1]
	if not commit then
		return
	end
	local sha = commit:match("^(%x+)")
	if not sha or sha:match("^0+$") then
		vim.notify("Uncommitted line", vim.log.levels.INFO)
		return
	end
	local rel = vim.fn.systemlist({ "git", "ls-files", "--full-name", file })[1]
	if not rel or rel == "" then
		return
	end
	vim.cmd("tabnew")
	vim.cmd("silent read !git show " .. sha .. ":" .. vim.fn.shellescape(rel))
	vim.cmd("1delete _")
	vim.bo.buftype = "nofile"
	vim.bo.bufhidden = "wipe"
	vim.bo.modifiable = false
	vim.bo.filetype = vim.filetype.match({ filename = file }) or ""
end, { desc = "Open file at commit of current line" })
map("n", "<leader>gs", function()
	require("gitsigns").stage_buffer()
end, { desc = "Stage/unstage buffer" })
map({ "n", "v" }, "<leader>gh", function()
	require("gitsigns").stage_hunk()
end, { desc = "Stage/unstage hunk" })

-- Git (mini.diff)
map("n", "<leader>gd", function()
	require("mini.diff").toggle_overlay(0)
end, { desc = "Toggle diff overlay" })
map("n", "]c", function()
	require("mini.diff").goto_hunk("next")
end, { desc = "Next diff hunk" })
map("n", "[c", function()
	require("mini.diff").goto_hunk("prev")
end, { desc = "Previous diff hunk" })

-- Git (codediff.nvim)
map("n", "<leader>dv", "<cmd>CodeDiff<cr>", { desc = "Toggle side-by-side diff" })
map("n", "<leader>dh", "<cmd>CodeDiff history %<cr>", { desc = "File git history" })
map("n", "<leader>dH", "<cmd>CodeDiff history<cr>", { desc = "Repo git history" })

-- Lazygit
map("n", "<leader>gg", function()
	Snacks.lazygit()
end, { desc = "Open Lazygit" })
