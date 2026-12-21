vim.loader.enable()

if vim.g.vscode then
	require("diegocch.vscode")
	return
end

Diegocch = require("diegocch.utils")

require("diegocch.config.options")
require("diegocch.config.keymaps")
require("diegocch.config.autocmds")
require("diegocch.config.commands")
require("diegocch.config.workarounds")
require("diegocch.plugins")
