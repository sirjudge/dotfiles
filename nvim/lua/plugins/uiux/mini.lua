return {
	{
		"nvim-mini/mini.comment",
		event = "VeryLazy",
		version = "*",
		opts = {
			-- Module mappings. Use `''` (empty string) to disable one.
			mappings = {
				-- Toggle comment (like `gcip` - comment inner paragraph) for both
				-- Normal and Visual modes
				comment = "<leader>cc",
				-- Toggle comment on current line
				comment_line = "<leader>cl",
				-- Toggle comment on visual selection
				comment_visual = "<leader>cv",
				-- Define 'comment' textobject (like `dgc` - delete whole comment block)
				-- Works also in Visual mode if mapping differs from `comment_visual`
				textobject = "<leader>co",
			},
		},
	},
	{
		"nvim-mini/mini.icons",
		version = false,
		config = function()
			require("mini.icons").setup()
		end,
	},
	{
		"nvim-mini/mini.pairs",
		event = "VeryLazy",
		version = false,
		config = function()
			require("mini.pairs").setup()
		end,
	},
}
