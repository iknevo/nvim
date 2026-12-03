return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ bufnr = 0 })
        end,
        mode = "",
        desc = "Format buffer",
      },
    },
    opts = {
      format_on_save = function(buf)
        if vim.g.autoformat == false or vim.b[buf].autoformat == false then
          return
        end
        return { timeout_ms = 1000, lsp_format = "fallback" }
      end,
      formatters_by_ft = {
        lua = { "stylua" },
        astro = { "prettier" },
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        json = { "prettier" },
        jsonc = { "prettier" },
        css = { "prettier" },
        graphql = { "prettier" },
        html = { "prettier" },
        less = { "prettier" },
        scss = { "prettier" },
        svelte = { "prettier" },
        vue = { "prettier" },
        yaml = { "prettier" },
        rust = { "rustfmt" },
        go = { lsp_format = "prefer" },
        python = { "ruff_organize_imports", "ruff_format" },
        http = { "kulala-fmt" },
      },
    },
  },
}
