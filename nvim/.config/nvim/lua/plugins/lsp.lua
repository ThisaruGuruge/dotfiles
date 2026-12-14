return {
  -- Mason: LSP installer
  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    build = ":MasonUpdate",
    config = function()
      require("mason").setup({
        ui = {
          border = "rounded",
          icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗",
          },
        },
      })
    end,
  },

  -- Mason LSP Config: Bridge between mason and lspconfig
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = {
      "williamboman/mason.nvim",
      "neovim/nvim-lspconfig",
      "saghen/blink.cmp",
    },
    lazy = false,
    config = function()
      -- mason-lspconfig >= 2.0 dropped the `handlers` setup option in favor
      -- of the native vim.lsp.config()/vim.lsp.enable() API (see :h vim.lsp.config).
      -- Per-server overrides are registered here, then `automatic_enable`
      -- below turns each one on for installed servers.
      local capabilities = require("blink.cmp").get_lsp_capabilities()

      -- Lua-specific settings
      vim.lsp.config("lua_ls", {
        capabilities = capabilities,
        settings = {
          Lua = {
            completion = {
              callSnippet = "Replace",
            },
            telemetry = {
              enable = false,
            },
          },
        },
      })

      -- Python-specific settings
      vim.lsp.config("pyright", {
        capabilities = capabilities,
        settings = {
          pyright = {
            -- Using Ruff's import organizer
            disableOrganizeImports = true,
          },
          python = {
            analysis = {
              autoSearchPaths = true,
              useLibraryCodeForTypes = true,
              diagnosticMode = "workspace",
              typeCheckingMode = "basic",
              -- Enable all language features
              autoImportCompletions = true,
            },
          },
        },
        on_attach = function(client, bufnr)
          -- Ensure Pyright provides navigation features
          client.server_capabilities.definitionProvider = true
          client.server_capabilities.referencesProvider = true
          client.server_capabilities.declarationProvider = true
          client.server_capabilities.implementationProvider = true
        end,
      })

      -- Ruff LSP for Python linting and code actions
      vim.lsp.config("ruff", {
        capabilities = capabilities,
        on_attach = function(client, bufnr)
          -- Disable Ruff's hover in favor of Pyright
          client.server_capabilities.hoverProvider = false
          -- Ruff doesn't provide navigation, only code actions
          client.server_capabilities.definitionProvider = false
          client.server_capabilities.referencesProvider = false
        end,
      })

      -- Go-specific settings
      vim.lsp.config("gopls", {
        capabilities = capabilities,
        settings = {
          gopls = {
            analyses = {
              unusedparams = true,
              unusedvariable = true,
              shadow = true,
              nilness = true,
            },
            staticcheck = true,
            gofumpt = true,
            usePlaceholders = true,
            completeUnimported = true,
            -- Inline annotations. `parameterNames` is the one that earns its
            -- keep in Go, where call sites are all positional; the rest fill in
            -- the types that `:=` and composite literals leave implicit.
            hints = {
              assignVariableTypes = true,
              compositeLiteralFields = true,
              compositeLiteralTypes = true,
              constantValues = true,
              functionTypeParameters = true,
              parameterNames = true,
              rangeVariableTypes = true,
            },
            -- Actionable lines above tests, //go:generate directives, and the
            -- module declaration. gc_details is left off: it annotates every
            -- escape/inline decision, which is noise unless you are chasing
            -- allocations.
            codelenses = {
              gc_details = false,
              generate = true,
              regenerate_cgo = true,
              run_govulncheck = true,
              test = true,
              tidy = true,
              upgrade_dependency = true,
              vendor = true,
            },
            -- Restrict workspace symbol search (<leader>fS) to this module's
            -- own packages, excluding dependencies and the stdlib
            symbolScope = "workspace",
          },
        },
      })

      -- Harper: grammar + spell in comments and markdown
      vim.lsp.config("harper_ls", {
        capabilities = capabilities,
        settings = {
          ["harper-ls"] = {
            maxFileLength = 1000000,
            linters = {
              spell_check = true,
              repeated_words = true,
              sentence_capitalization = false, -- too noisy in code comments
              unclosed_quotes = true,
            },
          },
        },
      })

      -- Typos: low-false-positive typo detection in identifiers, strings, and comments
      vim.lsp.config("typos_lsp", {
        capabilities = capabilities,
        init_options = {
          diagnosticSeverity = "Hint",
          -- Global user-level config; project _typos.toml is merged on top
          config = vim.fn.expand("~/.config/typos/_typos.toml"),
        },
      })

      -- Java-specific settings
      -- $MASON is set by mason.nvim's setup(); asking the registry instead
      -- raises "Cannot find package jdtls" on a fresh machine, before the
      -- registry has been downloaded, which aborts this whole config.
      local jdtls_path = vim.fn.expand("$MASON/packages/jdtls")
      local jdtls_launcher = vim.fn.glob(jdtls_path .. "/plugins/org.eclipse.equinox.launcher_*.jar")
      -- config_mac is the Intel build; Apple Silicon has its own directory
      local jdtls_config = jdtls_path .. (vim.uv.os_uname().machine == "arm64" and "/config_mac_arm" or "/config_mac")

      vim.lsp.config("jdtls", {
        capabilities = capabilities,
        cmd = {
          "java",
          "-Declipse.application=org.eclipse.jdt.ls.core.id1",
          "-Dosgi.bundles.defaultStartLevel=4",
          "-Declipse.product=org.eclipse.jdt.ls.core.product",
          "-Dlog.protocol=true",
          "-Dlog.level=ALL",
          "-Xms1g",
          "--add-modules=ALL-SYSTEM",
          "--add-opens",
          "java.base/java.util=ALL-UNNAMED",
          "--add-opens",
          "java.base/java.lang=ALL-UNNAMED",
          "-jar",
          jdtls_launcher,
          "-configuration",
          jdtls_config,
          "-data",
          vim.fn.stdpath("cache") .. "/jdtls-workspace/" .. vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t"),
        },
        -- Here you can configure project-specific settings, like runtimes
        -- See: https://github.com/mfussenegger/nvim-jdtls#project-specific-runtimes
        root_markers = { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" },
      })

      -- Groovy/Gradle: groovyls attaches to the `groovy` filetype, which
      -- Neovim already maps .gradle, .groovy, and Jenkinsfile to. Root
      -- markers cover both Gradle DSLs since a Groovy build.gradle can sit
      -- in a project whose settings file is Kotlin DSL. (vscode-gradle's
      -- `gradle_ls` was tried and rejected — see git history: its server
      -- only speaks over a named pipe that the VS Code extension's own
      -- TypeScript side creates and hands it the name of; it has no stdio
      -- mode, so a plain spawn-and-talk-over-stdio client like Neovim's
      -- can't drive it.) Known false positive: groovyls pools every open
      -- buffer into one shared Groovy CompilationUnit, and a script with no
      -- explicit class gets one inferred from its filename — so any two
      -- build.gradle buffers open at once (root + a submodule) collide on
      -- the inferred name "build" and it reports a bogus "duplicate class"
      -- warning on both. Harmless; clears when one of them is closed. No
      -- setting fixes it — it's the server sharing one compile pass across
      -- buffers, not something this config controls.
      --
      -- npm-groovy-lint (CodeNarc) is deliberately NOT wired into nvim-lint
      -- for the `groovy` filetype (see lint.lua) — CodeNarc's rulesets
      -- assume application code, not a build DSL, so every build.gradle
      -- lit up with irrelevant style warnings ("def for declaration should
      -- not be used", EJB-spec rules, duplicate string literals, ...).
      -- There's no CodeNarc "Gradle" ruleset to swap in, and no maintained
      -- Gradle-aware LSP for Neovim either — the gradle.nvim plugins
      -- (oclay1st/gradle.nvim, pandalec/gradle.nvim) are task runners (run
      -- tasks, browse dependencies) with no diagnostics of their own, so
      -- they don't help here. groovyls's compile-based errors are the only
      -- diagnostics build.gradle files get.
      --
      -- It IS still wired into conform (formatting.lua) as a formatter, but
      -- scoped via `-r` to just the Indentation/IndentationClosingBraces/
      -- IndentationComments CodeNarc rules — the only part of CodeNarc that
      -- is universally correct for a build script. Trailing-whitespace
      -- trimming comes from the separate, filetype-agnostic `trim_whitespace`
      -- formatter, not from npm-groovy-lint's own TrailingWhitespace rule.
      -- groovyls has no `documentFormattingProvider`/
      -- `documentRangeFormattingProvider` capability (checked its Java
      -- source), so there's no LSP-based formatting to fall back to.
      vim.lsp.config("groovyls", {
        capabilities = capabilities,
        root_markers = {
          "settings.gradle",
          "settings.gradle.kts",
          "build.gradle",
          "build.gradle.kts",
          "gradlew",
          "Jenkinsfile",
          ".git",
        },
      })

      require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls",
          "gopls",
          "pyright",
          "jdtls", -- Java LSP
          "ruff", -- Python linter + formatter (the only one; conform calls its binary)
          "ts_ls",
          "rust_analyzer",
          "bashls",
          "jsonls",
          "yamlls",
          "marksman", -- Markdown LSP
          "harper_ls", -- Grammar + spell in comments and markdown
          "typos_lsp", -- Typo detection in identifiers, strings, and comments
          "groovyls", -- Groovy language features
        },
        -- Enables every installed server via vim.lsp.enable(), picking up
        -- the vim.lsp.config() overrides registered above.
        automatic_enable = true,
      })
    end,
  },

  -- Lua development: Neovim API types, plugin definitions, and completion
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },

  -- LSP Config
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason-lspconfig.nvim",
    },
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      -- Set blink.cmp capabilities globally so native-API servers
      -- (e.g. ballerina) inherit them without extra per-server config.
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })

      -- Build a quickfix list from diagnostics, excluding spell/grammar sources,
      -- then open the window and jump to the first entry.
      local function is_spell_diag(d)
        local s = (d.source or ""):lower()
        return s:find("harper") ~= nil or s:find("typos") ~= nil
      end

      local function open_diag_qf(bufnr)
        local diags = vim.tbl_filter(function(d)
          return not is_spell_diag(d)
        end, vim.diagnostic.get(bufnr))
        local items = vim.diagnostic.toqflist(diags)
        vim.fn.setqflist({}, "r", {
          title = bufnr and "Buffer Diagnostics" or "Workspace Diagnostics",
          items = items,
        })
        vim.cmd("copen")
        if #items > 0 then
          vim.cmd("cfirst")
        end
      end

      -- LSP keybindings using LspAttach autocmd (Neovim 0.11+)
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local bufnr = args.buf
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          local opts = { buffer = bufnr, silent = true }

          -- Use Telescope for LSP features if available, otherwise fall back to built-in
          local has_telescope = pcall(require, "telescope.builtin")

          vim.keymap.set(
            "n",
            "gd",
            vim.lsp.buf.definition,
            vim.tbl_extend("force", opts, { desc = "Go to definition" })
          )
          vim.keymap.set(
            "n",
            "gD",
            vim.lsp.buf.declaration,
            vim.tbl_extend("force", opts, { desc = "Go to declaration" })
          )

          -- Neovim 0.11+ already ships grr/gri/grn/gra/gO (grt arrived in 0.12) as
          -- built-ins that call vim.lsp.buf.*. Only the three navigation ones are upgraded
          -- to Telescope pickers (preview + fuzzy filter); the rest stay as
          -- shipped. A custom bare `gr` or `gi` would sit on the `gr*` prefix
          -- and make every grr/gri/grn/gra wait out 'timeoutlen', and `gi`
          -- would shadow the built-in "insert at last insert position".
          if has_telescope then
            vim.keymap.set(
              "n",
              "grr",
              "<cmd>Telescope lsp_references<cr>",
              vim.tbl_extend("force", opts, { desc = "References" })
            )
            vim.keymap.set(
              "n",
              "gri",
              "<cmd>Telescope lsp_implementations<cr>",
              vim.tbl_extend("force", opts, { desc = "Implementations" })
            )
            vim.keymap.set(
              "n",
              "grt",
              "<cmd>Telescope lsp_type_definitions<cr>",
              vim.tbl_extend("force", opts, { desc = "Type definitions" })
            )
          end

          vim.keymap.set("n", "K", vim.lsp.buf.hover, vim.tbl_extend("force", opts, { desc = "Hover documentation" }))
          vim.keymap.set(
            "n",
            "<leader>lr",
            vim.lsp.buf.rename,
            vim.tbl_extend("force", opts, { desc = "Rename symbol" })
          )
          vim.keymap.set(
            "n",
            "<leader>la",
            vim.lsp.buf.code_action,
            vim.tbl_extend("force", opts, { desc = "Code action" })
          )
          -- Formatting is handled by conform.nvim (see formatting.lua)
          vim.keymap.set(
            "n",
            "<leader>ld",
            vim.diagnostic.open_float,
            vim.tbl_extend("force", opts, { desc = "Show diagnostics" })
          )
          vim.keymap.set("n", "<leader>lq", function()
            open_diag_qf(0)
          end, vim.tbl_extend("force", opts, { desc = "Buffer diagnostics to quickfix" }))
          -- [d and ]d are Neovim's built-in diagnostic jumps; the float on
          -- arrival comes from `jump.on_jump` in vim.diagnostic.config below.

          -- Inlay hints — parameter names and inferred types rendered inline.
          -- On by default wherever the server supports them, toggled per buffer
          -- because they get in the way when reading dense code.
          if client and client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
            vim.keymap.set("n", "<leader>lh", function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
            end, vim.tbl_extend("force", opts, { desc = "Toggle inlay hints" }))
          end

          -- Codelenses — "run test", "generate", "tidy", "upgrade dependency".
          -- enable() attaches its own buffer-change listener that keeps them
          -- refreshed, so no manual BufEnter/InsertLeave/TextChanged autocmd
          -- is needed on top of it.
          if client and client:supports_method("textDocument/codeLens") then
            vim.keymap.set(
              "n",
              "<leader>lc",
              vim.lsp.codelens.run,
              vim.tbl_extend("force", opts, { desc = "Run codelens" })
            )
            vim.lsp.codelens.enable(true, { bufnr = bufnr })
          end
        end,
      })

      -- Configure diagnostic display
      vim.diagnostic.config({
        virtual_text = true,
        signs = true,
        update_in_insert = false,
        underline = true,
        severity_sort = true,
        float = {
          border = "rounded",
          source = "always",
        },
        -- Open the diagnostic float after [d / ]d lands on a diagnostic.
        jump = {
          on_jump = function(_, bufnr)
            vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
          end,
        },
      })

      vim.keymap.set("n", "<leader>lW", function()
        open_diag_qf(nil)
      end, { noremap = true, silent = true, desc = "Workspace diagnostics to quickfix" })

      -- Spell/grammar navigation: jump between harper-ls and typos-lsp diagnostics only
      local function goto_spell(forward)
        local bufnr = vim.api.nvim_get_current_buf()
        local all = vim.diagnostic.get(bufnr)
        local spell = vim.tbl_filter(function(d)
          local s = (d.source or ""):lower()
          if s:find("harper") == nil and s:find("typos") == nil then
            return false
          end
          -- Skip namespaces silenced by <leader>th: what isn't displayed
          -- shouldn't be a jump target either.
          return vim.diagnostic.is_enabled({ bufnr = bufnr, ns_id = d.namespace })
        end, all)
        if #spell == 0 then
          vim.notify("No spell issues in buffer", vim.log.levels.INFO)
          return
        end
        table.sort(spell, function(a, b)
          if a.lnum ~= b.lnum then
            return a.lnum < b.lnum
          end
          return a.col < b.col
        end)
        local cursor = vim.api.nvim_win_get_cursor(0)
        local row, col = cursor[1] - 1, cursor[2]
        local target
        if forward then
          for _, d in ipairs(spell) do
            if d.lnum > row or (d.lnum == row and d.col > col) then
              target = d
              break
            end
          end
          target = target or spell[1]
        else
          for i = #spell, 1, -1 do
            local d = spell[i]
            if d.lnum < row or (d.lnum == row and d.col < col) then
              target = d
              break
            end
          end
          target = target or spell[#spell]
        end
        vim.api.nvim_win_set_cursor(0, { target.lnum + 1, target.col })
        vim.diagnostic.open_float()
      end

      vim.keymap.set("n", "<leader>zn", function()
        goto_spell(true)
      end, { desc = "Next spell/typo issue", silent = true })
      vim.keymap.set("n", "<leader>zp", function()
        goto_spell(false)
      end, { desc = "Previous spell/typo issue", silent = true })
      vim.keymap.set("n", "<leader>zf", vim.lsp.buf.code_action, { desc = "Fix spell/typo", silent = true })

      -- Every diagnostic namespace harper-ls publishes into for a buffer.
      -- Push diagnostics use one namespace per client; pull diagnostics use
      -- one per request id, so those are matched by name instead.
      local function harper_namespaces(bufnr)
        local out, seen = {}, {}
        local function add(ns)
          if ns and not seen[ns] then
            seen[ns] = true
            out[#out + 1] = ns
          end
        end
        for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr, name = "harper_ls" })) do
          add(vim.lsp.diagnostic.get_namespace(client.id))
          local prefix = ("nvim.lsp.%s.%d."):format(client.name, client.id)
          for ns_id, ns in pairs(vim.diagnostic.get_namespaces()) do
            if ns.name:sub(1, #prefix) == prefix then
              add(ns_id)
            end
          end
        end
        return out
      end

      -- Silence harper's grammar/spell suggestions in this buffer only. The
      -- server stays attached, so toggling back re-displays what it already
      -- knows, and typos-lsp plus real code diagnostics are untouched.
      vim.keymap.set("n", "<leader>th", function()
        local bufnr = vim.api.nvim_get_current_buf()
        local namespaces = harper_namespaces(bufnr)
        if #namespaces == 0 then
          vim.notify("harper-ls is not attached to this buffer", vim.log.levels.WARN)
          return
        end
        -- All of them are flipped together, so the first one's state is the
        -- buffer's state.
        local enable = not vim.diagnostic.is_enabled({ bufnr = bufnr, ns_id = namespaces[1] })
        for _, ns in ipairs(namespaces) do
          vim.diagnostic.enable(enable, { bufnr = bufnr, ns_id = ns })
        end
        vim.notify("Harper " .. (enable and "enabled" or "disabled") .. " for this buffer", vim.log.levels.INFO)
      end, { desc = "Toggle Harper (buffer)", silent = true })

      -- Filter code actions by title patterns and auto-apply when unambiguous.
      -- harper-ls: "Add "word" to the user/workspace/file dictionary."
      -- typos-lsp: "Ignore `word` in the project / in the configuration file"
      local function spell_action(patterns)
        return function()
          vim.lsp.buf.code_action({
            filter = function(action)
              local t = action.title:lower()
              for _, p in ipairs(patterns) do
                if t:find(p, 1, true) then
                  return true
                end
              end
              return false
            end,
            apply = true,
          })
        end
      end

      -- User/global: harper "user dictionary" + typos "configuration file"
      vim.keymap.set(
        "n",
        "<leader>zu",
        spell_action({ "user dictionary", "configuration file" }),
        { desc = "Add to user dictionary", silent = true }
      )
      -- Workspace/project: harper "workspace dictionary" + typos "in the project"
      vim.keymap.set(
        "n",
        "<leader>zw",
        spell_action({ "workspace dictionary", "in the project" }),
        { desc = "Add to workspace dictionary", silent = true }
      )
      -- Ignore lint: harper "Ignore Harper error." → persisted to ignored_lints file
      vim.keymap.set(
        "n",
        "<leader>zi",
        spell_action({ "ignore harper error" }),
        { desc = "Ignore this Harper lint", silent = true }
      )
    end,
  },
}
