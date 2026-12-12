-- Sync the terminal background with Neovim's while Neovim is open
local group = vim.api.nvim_create_augroup("TermBgSync", { clear = true })

vim.api.nvim_create_autocmd({ "UIEnter", "ColorScheme", "VimResume" }, {
  group = group,
  callback = function()
    local bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
    if bg then
      vim.api.nvim_ui_send(("\027]11;#%06x\027\\"):format(bg))
    end
  end,
})

vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
  group = group,
  callback = function()
    vim.api.nvim_ui_send("\027]111\027\\") -- restore foot's own background
  end,
})
