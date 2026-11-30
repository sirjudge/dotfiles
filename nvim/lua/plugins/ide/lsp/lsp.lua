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
				desc = "lsp format",
			},
			{
				"<leader>llc",
				function()
					local lsplogpath = vim.fn.stdpath("state") .. "/lsp.log"
					print(lsplogpath)
					if io.close(io.open(lsplogpath, "w+b")) == false then
						vim.notify("Clearning LSP Log failed.", vim.log.levels.WARN)
					end
				end,
				desc = "delete lsp log",
			},
		},
		opts = {
			servers = {
				organize_imports_on_format = true,
				enable_import_completion = true,
			},
		},
		config = function()
			local float_border_opts = {
				border = "single",
				winhighlight = "Normal:BlinkCmpMenu,NormalFloat:BlinkCmpMenu,FloatBorder:BlinkCmpMenuBorder",
			}

			local float_opts = vim.tbl_deep_extend("force", {}, float_border_opts, {
				max_width = 80,
				max_height = 30,
				focusable = true,
			})

			vim.diagnostic.config({
				float = float_opts,
				underline = true,
				update_in_insert = false,
				virtual_text = {
					spacing = 4,
					source = "if_many",
					prefix = "●",
				},
				codelens = {
					enabled = true,
				},
				severity_sort = true,
			})

			local orig_open_floating_preview = vim.lsp.util.open_floating_preview
			vim.lsp.util.open_floating_preview = function(contents, syntax, opts, ...)
				opts = opts or {}
				opts.border = opts.border or float_border_opts.border
				opts.winhighlight = opts.winhighlight or float_border_opts.winhighlight
				return orig_open_floating_preview(contents, syntax, opts, ...)
			end

			vim.lsp.handlers["textDocument/hover"] = vim.lsp.with(vim.lsp.handlers.hover, float_opts)
			vim.lsp.handlers["textDocument/signatureHelp"] = vim.lsp.with(vim.lsp.handlers.signature_help, float_opts)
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
					string.find(message, "[solution/open]")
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
				local level = ({ "ERROR", "WARN", "INFO", "LOG" })[result.type] or "UNKOWN"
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
				local level = ({ "ERROR", "WARN", "INFO", "LOG" })[result.type] or "UNKOWN"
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

			-- local project_library_path = "~\\Solutions"
			-- local global_node_modules = "~\\.npm\\node_modules"
			--
			-- TODO: Typescript LSP seems to do what I need out of box and angular lsp
			-- is a bit over the top for now
			-- vim.lsp.config["angularls"] = {
			-- 	cmd = {
			-- 		"ngserver",
			-- 		"--stdio",
			-- 		"--tsProbeLocations",
			-- 		project_library_path .. "," .. global_node_modules,
			-- 		"--ngProbeLocations",
			-- 		project_library_path .. "," .. global_node_modules,
			-- 	},
			-- 	capabilities = capabilities,
			-- 	filetypes = { "typescript", "html", "typescriptreact", "htmlangular" },
			-- 	root_markers = { "angular.json", "nx.json" },
			-- }
			-- vim.lsp.enable("angularls")

			vim.lsp.config["harper_ls"] = {
				cmd = { "harper-ls", "--stdio" },
				capabilities = capabilities,
				filetypes = { "markdown", "text", "gitcommit", "typst", "qml", "tex", "html", "json", "xml","yaml","toml" },
			}
			vim.lsp.enable("harper_ls")

            vim.lsp.config["qmls"] = {
                capabilities = capabilities,
            }
            vim.lsp.enable("qmls")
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
