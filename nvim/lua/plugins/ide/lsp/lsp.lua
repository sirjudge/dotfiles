return {
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		cmd = "LspInfo",
		dependencies = {
			{ "saghen/blink.cmp" },
		},
		keys = {
			{
				"gd",
				function()
					vim.lsp.buf.definition()
				end,
				desc = "Goto Definition",
			},
			{
				"<leader>gr",
				function()
					vim.lsp.buf.references()
				end,
				desc = "Goto References",
			},
			{
				"<leader>gi",
				function()
					vim.lsp.buf.implementation()
				end,
				desc = "lsp implementation",
			},
			{
				"<leader>lh",
				function()
					vim.lsp.buf.hover()
				end,
				desc = "LSP hover",
			},
			{
				"<leader>lr",
				function()
					vim.lsp.buf.rename()
				end,
				desc = "lsp rename",
			},
		},
		config = function()
			-- Set floating configuration options for blink and lsp pop ups
			local float_border_opts = {
				border = "single",
				winhighlight = "Normal:BlinkCmpMenu,NormalFloat:BlinkCmpMenu,FloatBorder:BlinkCmpMenuBorder",
			}
			local float_opts = vim.tbl_deep_extend("force", {}, float_border_opts, {
				max_width = 80,
				max_height = 30,
				focusable = true,
			})

			-- configure our diagnostic options
			vim.diagnostic.config({
				float = float_opts,
				underline = true,
				update_in_insert = false,
				virtual_text = {
					spacing = 4,
					source = "if_many",
					prefix = "●",
				},
				-- TODO: apparently moved to vim.lsp.codelens
				-- codelens = {
				-- 	enabled = true,
				-- },
				severity_sort = true,
			})
			vim.lsp.codelens.enable(true)

			-- when opening a preview context set the appearance of that floating
			-- context
			local orig_open_floating_preview = vim.lsp.util.open_floating_preview
			vim.lsp.util.open_floating_preview = function(contents, syntax, opts, ...)
				opts = opts or {}
				opts.border = opts.border or float_border_opts.border
				opts.winhighlight = opts.winhighlight or float_border_opts.winhighlight
				return orig_open_floating_preview(contents, syntax, opts, ...)
			end

			--TODO: These were depreciated after 0.12
			-- vim.lsp.handlers["textDocument/hover"] = vim.lsp.with(vim.lsp.handlers.hover, float_opts)
			-- vim.lsp.handlers["textDocument/signatureHelp"] = vim.lsp.with(vim.lsp.handlers.signature_help, float_opts)

			-- Trigger blink signature when lsp signature is called
			vim.lsp.buf.signature_help = function()
				require("blink.cmp.signature.trigger").show()
			end

			-- wonder if I should split these three by name message and result type and have one big method that runs each of the three.
			-- kinda overkill tho tbh
			local function should_suppress_lsp_message(name, message, result_type)
				if not message or message == "" then
					return true
				end

				--TODO: result_type is a number here, that's why the notification blocking wasn't
				--working earlier. I believe info was result_type 3 (seen from the order of log docs in neovim and in
				-- this list). This works as intended for now
				if
					--NOTE: passing addtiional 1,true to this makes it so it's not regexing on the [ and ]
					string.find(message, "[solution/open]", 1, true)
					or string.find(message, "Policy watcher not available")
					or string.find(message, "DotnetCliHelper")
					or string.find(message, "Language server initialized")
					or string.find(message, "Using dotnet executable configured on the PATH")
					or string.find(message, "Restoring Canonical.cs")
					or string.find(message, "Microsoft.CodeAnalysis.MSBuild.BuildHostProcessManager")
					or string.find(message, "Razor.LanguageClient.Cohost.RazorCohostDynamicRegistrationService")
					or string.find(message, "Endpoints.CohostConfigurationChangedService")
					or string.find(message, "VSCodeRemoteServicesInitializer")
					or string.find(message, "Endpoints.CohostConfigurationChangedService")
					or string.find(message, "textDocument/CodeLens")
				then
					return true
				end

				return false
			end

			-- Note: Need to come back and figure out why this exists
			vim.lsp.handlers["window/showMessage"] = function(_, result, ctx)
				local client = vim.lsp.get_client_by_id(ctx.client_id)
				local name = client and client.name or "LSP"
				local message = result and result.message or ""
				if should_suppress_lsp_message(name, message, result and result.type) then
					return
				end
				local level = ({ "ERROR", "WARN", "INFO", "DEBUG" })[result.type] or "UNKNOWN"
				Snacks.notify(message, {
					title = client and client.name or "LSP",
					level = vim.log.levels[level],
				})
			end

			vim.lsp.handlers["window/logMessage"] = function(_, result, ctx)
				local client = vim.lsp.get_client_by_id(ctx.client_id)
				local client_name = client and client.name or "LSP"
				local message = result and result.message or ""
				if should_suppress_lsp_message(client_name, message, result and result.type) then
					return
				end
				local level = ({ "ERROR", "WARN", "INFO", "DEBUG" })[result.type] or "UNKNOWN"
				Snacks.notify(message, { title = client_name, level = vim.log.levels[level] })
			end
			local capabilities = require("blink.cmp").get_lsp_capabilities()

			vim.lsp.config["lua_ls"] = {
				cmd = { "lua-language-server" },
				capabilities = capabilities,
				filetypes = { "lua" },
				root_markers = { ".git", ".luarc.json", ".luarc.jsonc", ".luacheckrc", "stylua.toml", "selene.toml" },
			}
			vim.lsp.enable("lua_ls")

			vim.lsp.config["harper_ls"] = {
				cmd = { "harper-ls", "--stdio" },
				capabilities = capabilities,
				filetypes = {
					"markdown",
					"text",
					"gitcommit",
					"typst",
					"qml",
					"tex",
					"html",
					"json",
					"xml",
					"yaml",
					"toml",
				},
			}
			vim.lsp.enable("harper_ls")

			vim.lsp.config["qmlls"] = {
				capabilities = capabilities,
			}
			vim.lsp.enable("qmlls")
		end,
	},
	{
		"nvimdev/lspsaga.nvim",
		keys = {
			{
				"<leader>lc",
				"<cmd>Lspsaga code_action<CR>",
				desc = "lsp code action",
			},
		},
		dependencies = {
			"nvim-treesitter/nvim-treesitter", -- optional
			"nvim-tree/nvim-web-devicons", -- optional
		},
		opts = {
			breadcrumbs = {
				enable = true,
				separator = ">",
				show_file = true,
				folder_level = 1,
				color_mode = true,
			},
			lightbulb = {
				enable = false,
			},
			ui = {
				border = "single",
				title = true,
			},
			beacon = {
				enable = false,
				frequency = 7,
			},
		},
	},
}
