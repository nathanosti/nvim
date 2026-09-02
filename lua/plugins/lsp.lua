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
        "vtsls",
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
        -- gopls/goimports/gofumpt vem do extra lazyvim.plugins.extras.lang.go
        "golangci-lint",

        -- --> C++ / CMake (ADICIONADO)
        "clangd", -- O servidor LSP principal
        "clang-format", -- O formatador padrão da indústria
        "cmakelang", -- Para formatar/lintar arquivos CMakeLists.txt
      })

      -- Dedupe: extras do LazyVim (go/typescript/tailwind/json) ja registram varios
      -- destes pacotes; nomes repetidos fazem o mason falhar com
      -- "Package is already installing".
      local seen, unique = {}, {}
      for _, pkg in ipairs(opts.ensure_installed) do
        if not seen[pkg] then
          seen[pkg] = true
          table.insert(unique, pkg)
        end
      end
      opts.ensure_installed = unique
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

      -- =====================================================================
      -- :TsCheck  -> por que o TS nao acha "@components/Foo"?
      -- Mostra qual raiz o vtsls escolheu, qual tsconfig vale para o arquivo
      -- atual e se esse tsconfig realmente define baseUrl/paths.
      -- =====================================================================
      local function read_jsonc(path)
        local ok, lines = pcall(vim.fn.readfile, path)
        if not ok then
          return nil
        end
        -- tsconfig e JSONC: descarta linhas de comentario e virgulas sobrando
        local kept = {}
        for _, line in ipairs(lines) do
          if not line:match("^%s*//") then
            table.insert(kept, line)
          end
        end
        local text = table.concat(kept, "\n")
        text = text:gsub("/%*.-%*/", "") -- comentarios de bloco
        text = text:gsub(",(%s*[}%]])", "%1") -- trailing commas
        local decoded_ok, decoded = pcall(vim.json.decode, text)
        return decoded_ok and decoded or nil
      end

      vim.api.nvim_create_user_command("TsCheck", function()
        local buf = vim.api.nvim_get_current_buf()
        local file = vim.api.nvim_buf_get_name(buf)
        local out = {}
        local function add(line)
          table.insert(out, line)
        end

        add("# TsCheck")
        add("arquivo : " .. (file ~= "" and file or "<sem nome>"))
        add("cwd     : " .. vim.fn.getcwd())

        local clients = vim.lsp.get_clients({ bufnr = buf })
        if #clients == 0 then
          add("clients : NENHUM LSP anexado a este buffer")
        end
        for _, c in ipairs(clients) do
          add(("client  : %s  root=%s"):format(c.name, c.root_dir or "<nil>"))
        end

        -- tsconfig mais proximo, subindo a arvore
        local found = vim.fs.find({ "tsconfig.json", "jsconfig.json" }, {
          path = file ~= "" and file or vim.fn.getcwd(),
          upward = true,
          limit = math.huge,
        })

        if #found == 0 then
          add("tsconfig: NAO ENCONTRADO acima deste arquivo -> o TS entra em modo")
          add("          single-file e nenhum alias funciona.")
        end

        for _, cfg in ipairs(found) do
          local data = read_jsonc(cfg)
          if not data then
            add(("tsconfig: %s  (nao consegui parsear)"):format(cfg))
          else
            local co = data.compilerOptions or {}
            local paths = co.paths
            local keys = {}
            for k in pairs(paths or {}) do
              table.insert(keys, k)
            end
            table.sort(keys)
            add(("tsconfig: %s"):format(cfg))
            add(("          extends  = %s"):format(data.extends or "<nenhum>"))
            add(("          baseUrl  = %s"):format(co.baseUrl or "<nenhum>"))
            if #keys > 0 then
              add(("          paths    = %s"):format(table.concat(keys, ", ")))
            else
              add("          paths    = <nenhum>  <-- causa provavel do erro")
            end
          end
        end

        local root = clients[1] and clients[1].root_dir
        if root then
          local tsdk = root .. "/node_modules/typescript/lib"
          add(("tsdk    : %s"):format(vim.fn.isdirectory(tsdk) == 1 and tsdk or "usando o TS embutido no vtsls"))
        end

        vim.notify(table.concat(out, "\n"), vim.log.levels.INFO, { title = "TsCheck" })
      end, { desc = "Diagnostica resolucao de modulos/alias do TypeScript" })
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
            ) or vim.fs.dirname(vim.fs.find(".git", { path = fname, upward = true })[1])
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
        -- Typescript setup (vtsls: server usado pelo LazyVim; "tsserver" nao existe mais)
        vtsls = {
          settings = {
            vtsls = {
              -- Usa o typescript do node_modules do projeto (respeita o tsconfig
              -- e os plugins de TS do projeto) em vez do TS embutido no vtsls.
              autoUseWorkspaceTsdk = true,
            },
            typescript = {
              -- Sem isso o tsserver estoura memoria em monorepo grande e passa a
              -- devolver "Cannot find module" em imports que existem.
              tsserver = { maxTsServerMemory = 8192 },
              preferences = {
                -- Auto-import escreve "@components/Foo" em vez de "../../components/Foo"
                importModuleSpecifier = "non-relative",
                includePackageJsonAutoImports = "auto",
              },
              inlayHints = {
                parameterNames = { enabled = "literal" },
                parameterTypes = { enabled = true },
                variableTypes = { enabled = false },
                propertyDeclarationTypes = { enabled = true },
                functionLikeReturnTypes = { enabled = true },
                enumMemberValues = { enabled = true },
              },
            },
            javascript = {
              preferences = {
                importModuleSpecifier = "non-relative",
              },
              inlayHints = {
                parameterNames = { enabled = "all" },
                parameterTypes = { enabled = true },
                variableTypes = { enabled = true },
                propertyDeclarationTypes = { enabled = true },
                functionLikeReturnTypes = { enabled = true },
                enumMemberValues = { enabled = true },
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
}
