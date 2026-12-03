return {
  {
    "mason-org/mason.nvim",
    opts = {},
  },
  {
    "mason-org/mason-lspconfig.nvim",
    opts = {
      automatic_enable = false,
      ensure_installed = {
        "lua_ls",
        "vtsls",
        "cssls",
        "tailwindcss",
        "basedpyright",
        "ruff",
        "svelte",
        "oxlint",
        "eslint",
        "gopls",
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = { "saghen/blink.cmp" },
    config = function()
      local servers = {
        lua_ls = {
          settings = {
            Lua = {
              runtime = { version = "LuaJIT" },
              workspace = { library = { vim.env.VIMRUNTIME } },
            },
          },
        },
        svelte = {},
        oxlint = {},
        eslint = {},
        cssls = {
          settings = {
            css = {
              validate = true,
              lint = {
                unknownAtRules = "ignore",
              },
            },
            scss = {
              validate = true,
              lint = {
                unknownAtRules = "ignore",
              },
            },
            less = {
              validate = true,
              lint = {
                unknownAtRules = "ignore",
              },
            },
          },
        },

        tailwindcss = {},
        vtsls = {},
        basedpyright = {},
        ruff = {},
        gopls = {
          settings = {
            gopls = {
              gofumpt = true,
              usePlaceholders = true,
              completeUnimported = true,
              staticcheck = true,
              semanticTokens = true,
              analyses = {
                nilness = true,
                unusedparams = true,
                unusedwrite = true,
                useany = true,
              },
              hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
              },
            },
          },
        },
      }

      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

      for name, opts in pairs(servers) do
        if next(opts) ~= nil then
          vim.lsp.config(name, opts)
        end
        vim.lsp.enable(name)
      end

      -- Go: organize imports (add missing / remove unused) on save via gopls.
      -- Formatting itself is done by conform (lsp_format fallback -> gopls + gofumpt).
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = vim.api.nvim_create_augroup("my.go.imports", { clear = true }),
        pattern = "*.go",
        callback = function(args)
          if vim.g.autoformat == false or vim.b[args.buf].autoformat == false then
            return
          end
          local client = vim.lsp.get_clients({ bufnr = args.buf, name = "gopls" })[1]
          if not client then
            return
          end
          local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
          params.context = { only = { "source.organizeImports" }, diagnostics = {} }
          local res = client:request_sync("textDocument/codeAction", params, 1000, args.buf)
          for _, action in ipairs(res and res.result or {}) do
            if action.edit then
              vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
            end
          end
        end,
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("my.lsp.keymaps", { clear = true }),
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if not client then
            return
          end
          local buf = args.buf

          local function map(mode, lhs, rhs, desc, capability)
            if capability and not client.server_capabilities[capability] then
              return
            end
            vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
          end

          map("n", "gd", function()
            Snacks.picker.lsp_definitions()
          end, "Goto Definition", "definitionProvider")
          map("n", "gr", function()
            Snacks.picker.lsp_references()
          end, "References", "referencesProvider")
          map("n", "<leader>cr", vim.lsp.buf.rename, "Rename", "renameProvider")
          map("n", "gI", function()
            Snacks.picker.lsp_implementations()
          end, "Goto Implementation", "implementationProvider")
          map("n", "gy", function()
            Snacks.picker.lsp_type_definitions()
          end, "Goto T[y]pe Definition", "typeDefinitionProvider")
          map("n", "<leader>ca", vim.lsp.buf.code_action, "Code Action", "codeActionProvider")
          map("v", "<leader>ca", vim.lsp.buf.code_action, "Code Action", "codeActionProvider")
        end,
      })
    end,
  },
}
