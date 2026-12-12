local handle = io.popen("cat ~/.config/themes/active 2>/dev/null")
local theme = handle:read("*a"):gsub("%s+", "")
handle:close()

local fg = (theme == "light") and "#000000" or "#ffffff"
local dim = (theme == "light") and "#888888" or "#555555"

-- Full Transparency
vim.api.nvim_set_hl(0, "Normal", { bg = "none", fg = fg })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none", fg = fg })
vim.api.nvim_set_hl(0, "SignColumn", { bg = "none" })
vim.api.nvim_set_hl(0, "EndOfBuffer", { bg = "none" })
vim.api.nvim_set_hl(0, "LineNr", { fg = dim })
vim.api.nvim_set_hl(0, "CursorLineNr", { fg = fg, bold = true })

-- Monochrome Syntax
vim.api.nvim_set_hl(0, "Comment", { fg = dim, italic = true })
vim.api.nvim_set_hl(0, "Keyword", { fg = fg, bold = true })
vim.api.nvim_set_hl(0, "String", { fg = fg, italic = true })
vim.api.nvim_set_hl(0, "Function", { fg = fg, bold = true })
