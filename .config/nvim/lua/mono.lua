-- Read the active system theme
local handle = io.popen("cat ~/.config/themes/active 2>/dev/null")
local theme = handle:read("*a"):gsub("%s+", "")
handle:close()

local fg = (theme == "light") and "#000000" or "#ffffff"
local dim = (theme == "light") and "#888888" or "#555555"

local function apply_transparency()
    -- Force the main editor to be transparent
    vim.api.nvim_set_hl(0, "Normal", { bg = "none", fg = fg })
    vim.api.nvim_set_hl(0, "NormalNC", { bg = "none", fg = fg })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none", fg = fg })

    -- Force the File Tree (NvimTree) to be transparent
    vim.api.nvim_set_hl(0, "NvimTreeNormal", { bg = "none", fg = fg })
    vim.api.nvim_set_hl(0, "NvimTreeNormalNC", { bg = "none", fg = fg })
    vim.api.nvim_set_hl(0, "NvimTreeEndOfBuffer", { bg = "none", fg = "none" })
    
    -- Force the Status Line and Vertical Splits to be transparent
    vim.api.nvim_set_hl(0, "StatusLine", { bg = "none", fg = fg, reverse = false })
    vim.api.nvim_set_hl(0, "StatusLineNC", { bg = "none", fg = dim, reverse = false })
    vim.api.nvim_set_hl(0, "WinSeparator", { bg = "none", fg = dim })
    vim.api.nvim_set_hl(0, "VertSplit", { bg = "none", fg = dim })
    
    -- Remove backgrounds from everything else
    local transparent_groups = {
        "LineNr", "CursorLineNr", "SignColumn", "EndOfBuffer",
        "Pmenu", "PmenuSel", "PmenuSbar", "PmenuThumb"
    }
    for _, group in ipairs(transparent_groups) do
        vim.api.nvim_set_hl(0, group, { bg = "none" })
    end

    -- Restore text formatting
    vim.api.nvim_set_hl(0, "LineNr", { fg = dim, bg = "none" })
    vim.api.nvim_set_hl(0, "CursorLineNr", { fg = fg, bold = true, bg = "none" })
    vim.api.nvim_set_hl(0, "Visual", { bg = fg, fg = "none" })
    vim.api.nvim_set_hl(0, "Comment", { fg = dim, italic = true })
    vim.api.nvim_set_hl(0, "Keyword", { fg = fg, bold = true })
    vim.api.nvim_set_hl(0, "String", { fg = fg, italic = true })
end

-- Apply immediately
apply_transparency()

-- Apply AGAIN after Neovim finishes loading all plugins (fixes the grey box)
vim.api.nvim_create_autocmd("VimEnter", {
    callback = function()
        apply_transparency()
    end,
})
