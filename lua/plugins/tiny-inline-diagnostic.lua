return {
  "rachartier/tiny-inline-diagnostic.nvim",
  event = "VeryLazy",
  priority = 1000,
  config = function()
    require("tiny-inline-diagnostic").setup({
      preset = "powerline",
      options = {
        add_messages = {
          display_count = true,
          messages = true,
        },
        multilines = {
          always_show = true,
          enabled = true,
        },
        show_source = {
          enabled = false,
        },
      },
    })

    vim.diagnostic.config({ virtual_text = false })
    local function clear_tiny_inline_backgrounds()
      local groups = vim.fn.getcompletion("TinyInlineDiagnostic", "highlight")
      for _, group in ipairs(groups) do
        local ok, hl = pcall(vim.api.nvim_get_hl, 0, {
          name = group,
          link = false,
        })
        if ok and hl then
          hl.bg = nil
          hl.ctermbg = nil

          pcall(vim.api.nvim_set_hl, 0, group, hl)
        end
      end
    end
    vim.schedule(clear_tiny_inline_backgrounds)
    vim.api.nvim_create_autocmd("ColorScheme", {
      callback = function()
        vim.schedule(clear_tiny_inline_backgrounds)
      end,
    })
  end,
}
