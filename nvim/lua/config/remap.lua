-- move highlited text up and down
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- append current line to above line and keep cursor at beginning of thel ine
vim.keymap.set("n", "J", "mzJ`z")

-- search terms are in the middle of the screen
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- when in normal visual mode, leader + y copies into system clipboard
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
vim.keymap.set("n", "<leader>Y", [["+Y]])

-- set ctrl+c to escape
vim.keymap.set("i", "<C-c>", "<Esc>")

-- unbind the holy hell that is capital Q
vim.keymap.set("n", "Q", "<nop>")

vim.keymap.set("n", "<C-h>", "<cmd>lua require('tmux').move_left()<CR>")
vim.keymap.set("n", "<C-j>", "<cmd>lua require('tmux').move_bottom()<CR>")
vim.keymap.set("n", "<C-k>", "<cmd>lua require('tmux').move_top()<CR>")
vim.keymap.set("n", "<C-l>", "<cmd>lua require('tmux').move_right()<CR>")
vim.keymap.set("n", "<C-\\>", "<cmd>lua require('tmux').toggle_zoom()<CR>")
