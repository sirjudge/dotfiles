-- todo: No idea why I have this but I don't think I need it
-- Ensure the config directory is in the runtime path
-- vim.opt.runtimepath:prepend(vim.fn.stdpath("config"))

-- Things we can skip loading to speed
-- up profile start time
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_tohtml = 1
vim.g.loaded_tutor = 1
vim.g.loaded_zipPlugin = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_rplugin = 1
vim.g.loaded_spellfile = 1
vim.g.loaded_gzip = 1

-- Worth keeping in case I need to modify my configuration back in
if vim.fn.has("win32") == 1 then
	vim.opt.shell = "pwsh"
	vim.opt.shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command"
	vim.opt.shellquote = ""
	vim.opt.shellxquote = ""
end

require("config")

-- this is also declared in set.lua, can remove if this isn't actually a problem
-- require("catppuccin").load "mocha"
vim.cmd("colorscheme lavender")
