return {
  -- =====================
  -- Filetype Laravel Blade
  -- =====================
  {
    "jwalton512/vim-blade",
    ft = { "blade", "php" },
    init = function()
      vim.filetype.add({
        pattern = {
          [".*%.blade%.php"] = "blade",
        },
      })
    end,
  },

  -- =====================
  -- Tools (Mason)
  -- =====================
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        "luacheck",
        "shellcheck",
        "shfmt",
        "tailwindcss-language-server",
        "typescript-language-server",
        "css-lsp",

        -- PHP / Laravel
        "intelephense",
        "phpcs",
        "php-cs-fixer",
        "pint",
        "blade-formatter",

        -- Python
        "pyright",
        "ruff",

        -- Go
        "gopls",
        "goimports",
        "gofumpt",
        "golangci-lint",

        -- --> C++ / CMake (ADICIONADO)
        "clangd", -- O servidor LSP principal
        "clang-format", -- O formatador padrão da indústria
        "cmakelang", -- Para formatar/lintar arquivos CMakeLists.txt
      })
    end,
  },

  -- =====================
  -- LSP servers
  -- =====================
  {
    "neovim/nvim-lspconfig",
    init = function()
      -- Ruff + Pyright setup (mantido)
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("lsp_attach_disable_ruff_hover", { clear = true }),
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client and client.name == "ruff" then
            client.server_capabilities.hoverProvider = false
          end
        end,
        desc = "LSP: Disable hover capability from Ruff",
      })
    end,
    opts = {
      inlay_hints = { enabled = true },
      ---@type lspconfig.options
      servers = {
        cssls = {},
        html = {},

        -- --> C++ (CLANGD) - Configuração Robusta
        clangd = {
          keys = {
            -- Atalho útil para alternar entre Header (.h) e Source (.cpp)
            { "<leader>ch", "<cmd>ClangdSwitchSourceHeader<cr>", desc = "Switch Source/Header (C/C++)" },
          },
          root_dir = function(fname)
            return require("lspconfig.util").root_pattern(
              "Makefile",
              "configure.ac",
              "configure.in",
              "config.h.in",
              "meson.build",
              "meson_options.txt",
              "build.ninja"
            )(fname) or require("lspconfig.util").root_pattern("compile_commands.json", "compile_flags.txt")(
              fname
            ) or require("lspconfig.util").find_git_ancestor(fname)
          end,
          capabilities = {
            offsetEncoding = { "utf-16" }, -- Corrige erro comum de encoding no Neovim
          },
          cmd = {
            "clangd",
            "--background-index", -- Indexa arquivos em background
            "--clang-tidy", -- Ativa linter integrado
            "--header-insertion=iwyu", -- Insere headers automaticamente (Include What You Use)
            "--completion-style=detailed",
            "--function-arg-placeholders",
            "--fallback-style=llvm",
          },
          init_options = {
            usePlaceholders = true,
            completeUnimported = true,
            clangdFileStatus = true,
          },
        },

        -- --> CMake (Para editar o CMakeLists.txt com inteligência)
        neocmake = {},

        -- Tailwind setup (mantido)
        tailwindcss = {
          root_dir = function(...)
            return require("lspconfig.util").root_pattern(".git")(...)
          end,
        },
        -- Typescript setup (mantido)
        tsserver = {
          root_dir = function(...)
            return require("lspconfig.util").root_pattern(".git")(...)
          end,
          single_file_support = false,
          settings = {
            typescript = {
              inlayHints = {
                includeInlayParameterNameHints = "literal",
                includeInlayParameterNameHintsWhenArgumentMatchesName = false,
                includeInlayFunctionParameterTypeHints = true,
                includeInlayVariableTypeHints = false,
                includeInlayPropertyDeclarationTypeHints = true,
                includeInlayFunctionLikeReturnTypeHints = true,
                includeInlayEnumMemberValueHints = true,
              },
            },
            javascript = {
              inlayHints = {
                includeInlayParameterNameHints = "all",
                includeInlayParameterNameHintsWhenArgumentMatchesName = false,
                includeInlayFunctionParameterTypeHints = true,
                includeInlayVariableTypeHints = true,
                includeInlayPropertyDeclarationTypeHints = true,
                includeInlayFunctionLikeReturnTypeHints = true,
                includeInlayEnumMemberValueHints = true,
              },
            },
          },
        },
        -- Lua setup (mantido)
        lua_ls = {
          single_file_support = true,
          settings = {
            Lua = {
              workspace = { checkThirdParty = false },
              completion = { workspaceWord = true, callSnippet = "Both" },
              hint = {
                enable = true,
                setType = false,
                paramType = true,
                paramName = "Disable",
                semicolon = "Disable",
                arrayIndex = "Disable",
              },
              doc = { privateName = { "^_" } },
              type = { castNumberToInteger = true },
              diagnostics = {
                disable = { "incomplete-signature-doc", "trailing-space" },
                groupSeverity = { strong = "Warning", strict = "Warning" },
              },
              format = { enable = false },
            },
          },
        },

        -- PHP setup (mantido)
        intelephense = {
          root_dir = function(...)
            return require("lspconfig.util").root_pattern("composer.json", ".git")(...)
          end,
          settings = {
            intelephense = {
              files = { maxSize = 5000000 },
              environment = { phpVersion = "8.2.0" },
            },
          },
        },

        -- Python setup (mantido)
        pyright = {
          settings = {
            pyright = { disableOrganizeImports = true },
          },
        },
        ruff = {},

        -- Go setup (mantido)
        gopls = {
          settings = {
            gopls = {
              gofumpt = true,
              codelenses = {
                generate = true,
                test = true,
                tidy = true,
                upgrade_dependency = true,
                vendor = true,
                run_govulncheck = true,
              },
              hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                compositeLiteralTypes = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
              },
              analyses = { nilness = true, unusedparams = true, unusedwrite = true, useany = true },
              usePlaceholders = true,
              completeUnimported = true,
              staticcheck = true,
              directoryFilters = { "-.git", "-.vscode", "-.idea", "-node_modules" },
              semanticTokens = true,
            },
          },
        },
      },
      setup = {},
    },
  },

  -- =====================
  -- Formatter (Conform)
  -- =====================
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}

      -- Python
      opts.formatters_by_ft.python = { "ruff_fix", "ruff_format", "ruff_organize_imports" }
      -- Go
      opts.formatters_by_ft.go = { "gofumpt", "goimports" }
      -- PHP
      opts.formatters_by_ft.php = { "pint", "php_cs_fixer" }
      -- Blade
      opts.formatters_by_ft.blade = { "blade-formatter" }

      -- --> C++ / CMake (ADICIONADO)
      -- Usa clang-format para C e C++
      opts.formatters_by_ft.c = { "clang-format" }
      opts.formatters_by_ft.cpp = { "clang-format" }

      -- Usa cmake_format (do pacote cmakelang) para CMakeLists.txt
      opts.formatters_by_ft.cmake = { "cmake_format" }
    end,
  },

  -- =====================
  -- Completion
  -- =====================
  {
    "nvim-cmp",
    dependencies = { "hrsh7th/cmp-emoji" },
    opts = function(_, opts)
      table.insert(opts.sources, { name = "emoji" })
    end,
  },
}
