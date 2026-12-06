return {
	{
		"yonatanperel/lake-dweller.nvim",
		lazy = false,
		config = function()
			require("lake-dweller").setup({
				variant = "lake-dweller", -- "lake-dweller", "pond-dweller", or "ocean-dweller"
			})
		end,
	},
	{
		"Abstract-IDE/Abstract-cs",
		lazy = false,
	},
	{
		"lettertwo/laserwave.nvim",
		lazy = false,
	},
	{
		"rose-pine/neovim",
		lazy = false,
	},
	{
		"folke/tokyonight.nvim",
		lazy = false,
	},
	{
		"catppuccin/nvim",
		name = "catppuccin",
		opts = {
			integrations = {
				aerial = false,
				alpha = false,
				cmp = false,
				dashboard = false,
				flash = true,
				fzf = true,
				grug_far = true,
				gitsigns = false,
				headlines = true,
				illuminate = false,
				indent_blankline = { enabled = false },
				leap = false,
				lsp_trouble = true,
				mason = true,
				mini = true,
				navic = { enabled = true, custom_bg = "lualine" },
				neotest = false,
				neotree = false,
				noice = false,
				notify = false,
				snacks = true,
				telescope = false,
				treesitter_context = true,
				which_key = true,
			},
		},
	},
	{
		"uhs-robert/oasis.nvim",
		lazy = false,
		config = function()
			require("oasis").setup() -- (see Configuration below for all customization options)
		end,
	},
	{
		url = "https://codeberg.org/jthvai/lavender.nvim",
		branch = "stable", -- versioned tags + docs updates from main
		lazy = false,
	},
	{
		"nyoom-engineering/oxocarbon.nvim",
		lazy = false,
	},
	{
		"comfysage/cuddlefish.nvim",
		lazy = false,
		config = function()
			require("cuddlefish").setup({
				theme = {
					accent = "pink",
				},
				editor = {
					transparent_background = false,
				},
				style = {
					tabline = { "reverse" },
					search = { "italic", "reverse" },
					incsearch = { "italic", "reverse" },
					types = { "italic" },
					keyword = { "italic" },
					comment = { "italic" },
				},
				lsp_styles = {
					underlines = {
						errors = { "undercurl" },
						hints = { "undercurl" },
						warnings = { "undercurl" },
						information = { "undercurl" },
					},
				},
				overrides = function(colors)
					return {}
				end,
			})
		end,
	},
}
