local mason_ensure_installed = { "bashls", "cssls", "html", "jdtls", "tsserver", "jsonls", "marksman", "lua_ls" }
local lsp_config = { "bashls", "cssls", "html", "tsserver", "jsonls", "marksman", "lua_ls" }

local lsp = {
  "williamboman/mason.nvim",
  build = ":MasonUpdate",
  dependencies = {
    "williamboman/mason-lspconfig.nvim",
    "neovim/nvim-lspconfig",
    "hrsh7th/cmp-nvim-lsp",
  },
  config = function()
    -- setup mason
    require("mason").setup()

    -- setup mason-lspconfig and intall lsp servers
    require("mason-lspconfig").setup({
      ensure_installed = mason_ensure_installed,
    })

    -- setup lspconfig
    vim.diagnostic.config({ float = { border = "rounded" } })

    vim.lsp.inlay_hint.enable(true)

    local handlers = {
      ["textDocument/hover"] = vim.lsp.with(vim.lsp.handlers.hover, { border = "rounded" }),
      ["textDocument/signatureHelp"] = vim.lsp.with(vim.lsp.handlers.signature_help, { border = "rounded" }),
    }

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
            enable = true
          }
        },
      },
    }

    local typescript_setup = {
      handlers = handlers,
      capabilities = capabilities,
      init_options = {
        preferences = {
          includeInlayParameterNameHints = 'all',
          includeInlayParameterNameHintsWhenArgumentMatchesName = true,
          includeInlayFunctionParameterTypeHints = true,
          includeInlayVariableTypeHints = true,
          includeInlayPropertyDeclarationTypeHints = true,
          includeInlayFunctionLikeReturnTypeHints = true,
          includeInlayEnumMemberValueHints = true,
          importModuleSpecifierPreference = 'non-relative',
        },
      },
    }

    local other_setup = {
      handlers = handlers,
      capabilities = capabilities,
    }

    local lspconfig = require("lspconfig")
    for _, lsp in ipairs(lsp_config) do
      if lsp == "bashls" then
        lspconfig[lsp].setup(bash_setup)
      elseif lsp == "lua_ls" then
        lspconfig[lsp].setup(lua_setup)
      elseif lsp == 'tsserver' then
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
  config = function()
    local jdtls = require("jdtls")
    local jdtls_dap = require("jdtls.dap")
    local jdtls_setup = require("jdtls.setup")
    local home = os.getenv("HOME")

    local root_markers = { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" }
    local root_dir = jdtls_setup.find_root(root_markers)

    local project_name = vim.fn.fnamemodify(root_dir, ":p:h:t")
    local workspace_dir = home .. "/.cache/jdtls/workspace/" .. project_name

    -- 💀
    local path_to_mason_packages = home .. "/.local/share/nvim/mason/packages"

    local path_to_jdtls = path_to_mason_packages .. "/jdtls"
    local path_to_jdebug = path_to_mason_packages .. "/java-debug-adapter"
    local path_to_jtest = path_to_mason_packages .. "/java-test"

    local path_to_config = path_to_jdtls .. "/config_mac"
    local lombok_path = path_to_jdtls .. "/lombok.jar"

    -- 💀
    local path_to_jar = path_to_jdtls .. "/plugins/org.eclipse.equinox.launcher_1.6.900.v20240613-2009.jar"

    local bundles = {
      vim.fn.glob(path_to_jdebug .. "/extension/server/com.microsoft.java.debug.plugin-*.jar", true),
    }

    vim.list_extend(bundles, vim.split(vim.fn.glob(path_to_jtest .. "/extension/server/*.jar", true), "\n"))

    -- LSP settings for Java.
    local on_attach = function(_, bufnr)
      jdtls.setup_dap({ hotcodereplace = "auto" })
      jdtls_dap.setup_dap_main_class_configs()
    end

    local capabilities = {
      workspace = {
        configuration = true,
      },
      textDocument = {
        completion = {
          completionItem = {
            snippetSupport = true,
          },
        },
      },
    }

    local handlers = {
      ["textDocument/hover"] = vim.lsp.with(vim.lsp.handlers.hover, { border = "rounded" }),
      ["textDocument/signatureHelp"] = vim.lsp.with(vim.lsp.handlers.signature_help, { border = "rounded" }),
    }

    local config = {
      flags = {
        allow_incremental_sync = true,
      },
    }

    config.cmd = {
      home .. "/.sdkman/candidates/java/17.0.12-amzn/bin/java",
      "-Declipse.application=org.eclipse.jdt.ls.core.id1",
      "-Dosgi.bundles.defaultStartLevel=4",
      "-Declipse.product=org.eclipse.jdt.ls.core.product",
      "-Dlog.protocol=true",
      "-Dlog.level=ALL",
      "-Xmx1g",
      "-javaagent:" .. lombok_path,
      "--add-modules=ALL-SYSTEM",
      "--add-opens",
      "java.base/java.util=ALL-UNNAMED",
      "--add-opens",
      "java.base/java.lang=ALL-UNNAMED",
      "-jar",
      path_to_jar,
      "-configuration",
      path_to_config,
      "-data",
      workspace_dir,
    }

    config.settings = {
      java = {
        references = {
          includeDecompiledSources = true,
        },
        format = {
          enabled = true,
          settings = {
            url = vim.fn.stdpath("config") .. "/lang_servers/intellij-java-google-style.xml",
            profile = "GoogleStyle",
          },
        },
        eclipse = {
          downloadSources = true,
        },
        maven = {
          downloadSources = true,
        },
        signatureHelp = { enabled = true },
        contentProvider = { preferred = "fernflower" },
        completion = {
          favoriteStaticMembers = {
            "org.hamcrest.MatcherAssert.assertThat",
            "org.hamcrest.Matchers.*",
            "org.hamcrest.CoreMatchers.*",
            "org.junit.jupiter.api.Assertions.*",
            "java.util.Objects.requireNonNull",
            "java.util.Objects.requireNonNullElse",
            "org.mockito.Mockito.*",
          },
          filteredTypes = {
            "com.sun.*",
            "io.micrometer.shaded.*",
            "java.awt.*",
            "jdk.*",
            "sun.*",
          },
          importOrder = {
            "java",
            "javax",
            "com",
            "org",
          },
        },
        sources = {
          organizeImports = {
            starThreshold = 9999,
            staticStarThreshold = 9999,
          },
        },
        codeGeneration = {
          toString = {
            template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}",
          },
          useBlocks = true,
        },
        configuration = {
          runtimes = {
            {
              name = "JavaSE-17",
              path = home .. "/.sdkman/candidates/java/17.0.12-amzn/",
            },
            {
              name = "JavaSE-11",
              path = home .. "/.sdkman/candidates/java/11.0.18-ms/",
            },
            {
              name = "JavaSE-1.8",
              path = home .. "/.sdkman/candidates/java/8.0.362-amzn/",
            },
          },
        },
      },
    }

    config.on_attach = on_attach
    config.capabilities = capabilities
    config.handlers = handlers
    config.on_init = function(client, _)
      client.notify("workspace/didChangeConfiguration", { settings = config.settings })
    end

    local extendedClientCapabilities = require("jdtls").extendedClientCapabilities
    extendedClientCapabilities.resolveAdditionalTextEditsSupport = true

    config.init_options = {
      bundles = bundles,
      extendedClientCapabilities = extendedClientCapabilities,
    }

    -- Start Server
    require("jdtls").start_or_attach(config)

    vim.opt.tabstop = 4
    vim.opt.shiftwidth = 4
  end,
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
