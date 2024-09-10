local mason_ensure_installed = { "bashls", "cssls", "html", "jdtls", "tsserver", "jsonls", "marksman", "lua_ls" }
local mason_tools_ensure_installed = { "java-debug-adapter", "java-test" }
local lsp_servers = { "bashls", "cssls", "html", "tsserver", "jsonls", "marksman", "lua_ls" }

local handlers = {
	["textDocument/hover"] = vim.lsp.with(vim.lsp.handlers.hover, { border = "rounded" }),
	["textDocument/signatureHelp"] = vim.lsp.with(vim.lsp.handlers.signature_help, { border = "rounded" }),
}

local lsp = {
	"williamboman/mason.nvim",
	build = ":MasonUpdate",
	dependencies = {
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		"williamboman/mason-lspconfig.nvim",
		"neovim/nvim-lspconfig",
		"hrsh7th/cmp-nvim-lsp",
	},
	config = function()
		-- setup mason, mason-lspconfig and mason-tool-installer
		require("mason").setup()
		require("mason-lspconfig").setup({ ensure_installed = mason_ensure_installed })
		require("mason-tool-installer").setup({ ensure_installed = mason_tools_ensure_installed })

		-- setup lspconfig
		vim.diagnostic.config({ float = { border = "rounded" } })

		vim.lsp.inlay_hint.enable(true)

		local capabilities = require("cmp_nvim_lsp").default_capabilities()

		local bash_setup = {
			filetypes = { "sh", "zsh" },
			handlers = handlers,
			capabilities = capabilities,
			root_dir = function()
				return vim.loop.cwd()
			end,
			settings = {
				bashide = {
					globpattern = "*@(.sh|.inc|.bash|.command)",
				},
			},
		}

		local lua_setup = {
			handlers = handlers,
			capabilities = capabilities,
			settings = {
				Lua = {
					diagnostics = {
						globals = { "vim" },
					},
					hint = {
						enable = true,
					},
				},
			},
		}

		local typescript_setup = {
			handlers = handlers,
			capabilities = capabilities,
			root_dir = require("lspconfig.util").root_pattern(
				"package.json",
				"tsconfig.json",
				".git",
				"webpack.config.js"
			),
			init_options = {
				preferences = {
					includeInlayParameterNameHints = "none",
					includeInlayParameterNameHintsWhenArgumentMatchesName = false,
					includeInlayFunctionParameterTypeHints = false,
					includeInlayVariableTypeHints = false,
					includeInlayPropertyDeclarationTypeHints = false,
					includeInlayFunctionLikeReturnTypeHints = true,
					includeInlayEnumMemberValueHints = true,
					importModuleSpecifierPreference = "non-relative",
				},
			},
		}

		local other_setup = {
			handlers = handlers,
			capabilities = capabilities,
		}

		local lspconfig = require("lspconfig")
		for _, lsp in ipairs(lsp_servers) do
			if lsp == "bashls" then
				lspconfig[lsp].setup(bash_setup)
			elseif lsp == "lua_ls" then
				lspconfig[lsp].setup(lua_setup)
			elseif lsp == "tsserver" then
				lspconfig[lsp].setup(typescript_setup)
			else
				lspconfig[lsp].setup(other_setup)
			end
		end
	end,
}

local jdtls = {
	"mfussenegger/nvim-jdtls",
	ft = "java",
}

local autocompletion = {
	"hrsh7th/nvim-cmp",
	dependencies = {
		"hrsh7th/cmp-nvim-lsp",
		"hrsh7th/cmp-buffer",
		"hrsh7th/cmp-path",
		"hrsh7th/cmp-cmdline",
		"rcarriga/cmp-dap",
	},
	event = "InsertEnter",
	config = function()
		local cmp = require("cmp")

		cmp.setup({
			enabled = function()
				return vim.api.nvim_get_option_value("buftype", { buf = 0 }) ~= "prompt"
					or require("cmp_dap").is_dap_buffer()
			end,
			formatting = {
				expandable_indicator = true,
				fields = { "kind", "abbr", "menu" },
				format = function(entry, vim_item)
					local raw_kind = vim_item.kind and vim_item.kind or ""
					local icon = require("mini.icons").get("lsp", raw_kind)
					vim_item.kind = icon
					vim_item.menu = raw_kind

					return vim_item
				end,
			},
			snippet = {
				expand = function(args)
					vim.snippet.expand(args.body)
				end,
			},
			mapping = cmp.mapping.preset.insert({
				["<C-b>"] = cmp.mapping.scroll_docs(-4),
				["<C-f>"] = cmp.mapping.scroll_docs(4),
				["<C-Space>"] = cmp.mapping.complete(),
				["<C-e>"] = cmp.mapping.abort(),
				["<CR>"] = cmp.mapping.confirm({ select = true }),
				["<C-j>"] = cmp.mapping(function(fallback)
					(cmp.visible() and cmp.select_next_item or fallback)()
				end, { "i", "s" }),
				["<C-k>"] = cmp.mapping(function(fallback)
					(cmp.visible() and cmp.select_prev_item or fallback)()
				end, { "i", "s" }),
			}),
			sources = cmp.config.sources({
				{ name = "path" },
				{ name = "nvim_lsp" },
			}, {
				{ name = "buffer" },
			}),
		})

		cmp.setup.filetype({ "dap-repl", "dapui-watches", "dapui-hover" }, {
			sources = {
				{ name = "dap" },
			},
		})
	end,
}

local formatting = {
	"stevearc/conform.nvim",
	event = "VeryLazy",
	config = function()
		require("conform").setup({
			formatters_by_ft = {
				lua = { "stylua" },
				javascript = { "prettier", stop_after_first = true },
				typescript = { "prettier", stop_after_first = true },
				javascriptreact = { "prettier", stop_after_first = true },
				typescriptreact = { "prettier", stop_after_first = true },
			},
			notify_on_error = true,
			format_on_save = {
				timeout_ms = 500,
				lsp_format = "fallback",
			},
		})
	end,
}

return { lsp, jdtls, autocompletion, formatting }
