return {
	{
		"onsails/lspkind.nvim",
		event = { "BufReadPre", "BufNewFile" },
	},
	{
		"saghen/blink.cmp",
		lazy = false,
		dependencies = "rafamadriz/friendly-snippets",
		version = "*",
		---@module 'blink.cmp'
		---@type blink.cmp.Config
		opts = {
			keymap = {
				preset = "default",
			},
			appearance = {
				use_nvim_cmp_as_default = false,
				nerd_font_variant = "mono",
			},
			fuzzy = { implementation = "prefer_rust_with_warning" },
			sources = {
				default = { "lsp", "path", "buffer", "easy-dotnet", "snippets" },
				providers = {
					["easy-dotnet"] = {
						name = "easy-dotnet",
						enabled = true,
						module = "easy-dotnet.completion.blink",
						score_offset = 10000,
						async = true,
					},
				},
			},
			completion = {
				menu = {
					border = "single",
					draw = {
						treesitter = { "lsp" },
						columns = { { "kind_icon" }, { "label", "label_description", gap = 1 } },
						components = {
							kind_icon = {
								text = function(ctx)
									if ctx.source_name ~= "Path" then
										return require("lspkind").symbol_map[ctx.kind] or "" .. ctx.icon_gap
									end
									local is_unknown_type = vim.tbl_contains(
										{ "link", "socket", "fifo", "char", "block", "unknown" },
										ctx.item.data.type
									)
									local mini_icon, _ = require("mini.icons").get(
										is_unknown_type and "os" or ctx.item.data.type,
										is_unknown_type and "" or ctx.label
									)

									return (mini_icon or ctx.kind_icon) .. ctx.icon_gap
								end,

								highlight = function(ctx)
									if ctx.source_name ~= "Path" then
										return ctx.kind_hl
									end

									local is_unknown_type = vim.tbl_contains(
										{ "link", "socket", "fifo", "char", "block", "unknown" },
										ctx.item.data.type
									)
									local mini_icon, mini_hl = require("mini.icons").get(
										is_unknown_type and "os" or ctx.item.data.type,
										is_unknown_type and "" or ctx.label
									)
									return mini_icon ~= nil and mini_hl or ctx.kind_hl
								end,
							},
							label = {
								width = { fill = true, max = 60 },
								text = function(ctx)
									return ctx.label .. ctx.label_detail
								end,
								highlight = function(ctx)
									local label = ctx.label
									local highlights = {
										{
											0,
											#label,
											group = ctx.deprecated and "BlinkCmpLabelDeprecated" or "BlinkCmpLabel",
										},
									}
									if ctx.label_detail then
										table.insert(
											highlights,
											{ #label, #label + #ctx.label_detail, group = "BlinkCmpLabelDetail" }
										)
									end

									if vim.list_contains(ctx.self.treesitter, ctx.source_id) and not ctx.deprecated then
										vim.list_extend(
											highlights,
											require("blink.cmp.completion.windows.render.treesitter").highlight(ctx)
										)
									end

									for _, idx in ipairs(ctx.label_matched_indices) do
										table.insert(highlights, { idx, idx + 1, group = "BlinkCmpLabelMatch" })
									end

									return highlights
								end,
							},
							label_description = {
								width = { max = 30 },
								text = function(ctx)
									return ctx.label_description
								end,
								highlight = "BlinkCmpLabelDescription",
							},
						},
					},
				},
				documentation = {
					auto_show = true,
					auto_show_delay_ms = 300,
					window = {
						border = "single",
						winhighlight = "Normal:BlinkCmpDoc,FloatBorder:BlinkCmpDocBorder",
					},
				},
				accept = {
					auto_brackets = { enabled = true },
				},
				ghost_text = {
					enabled = true,
				},
				keyword = {
					range = "prefix",
				},
			},
			signature = {
				enabled = true,
				window = {
					border = "single",
					winhighlight = "Normal:BlinkCmpMenu,FloatBorder:BlinkCmpMenuBorder",
				},
			},
		},
		opts_extend = { "sources.default" },
	},
}
