-- 1. Basic Settings & Full-Size UI
vim.g.mapleader = " "
vim.opt.number = true
vim.opt.relativenumber = false
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.termguicolors = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.updatetime = 250

-- Force full size terminal usage (removes side gutters)
vim.opt.signcolumn = "yes:1"
vim.opt.numberwidth = 2
vim.opt.foldcolumn = "0"
vim.opt.laststatus = 3
vim.opt.cmdheight = 1

-- 2. We commented out mono.lua so Catppuccin can take over
-- require("mono")

-- 3. Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
end
vim.opt.rtp:prepend(lazypath)

-- 4. Plugins (Lightweight Python Setup)
require("lazy").setup({
  -- Catppuccin Colorscheme (Transparent)
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    lazy = false,
    config = function()
      require("catppuccin").setup({
        flavour = "mocha", -- Mocha is the dark variant
        transparent_background = false,
      })
      vim.cmd.colorscheme("catppuccin")
      
    end
  },
  -- File Tree
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1
      require("nvim-tree").setup({
        view = { width = 30 },
        renderer = { group_empty = true },
        filters = { dotfiles = true },
      })
      vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { desc = "Toggle File Explorer" })
    end
  },
  -- Treesitter (Syntax Highlighting)
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup({
        ensure_installed = { "python", "lua", "bash", "json", "markdown" },
        auto_install = true,
      })
    end
  },
  -- LSP (Python Language Server)
  {
    "neovim/nvim-lspconfig",
    config = function()
      vim.lsp.config('pylsp', {
        settings = {
          pylsp = {
            plugins = {
              pycodestyle = { enabled = false },
              pyflakes = { enabled = false },
              mccabe = { enabled = false },
            }
          }
        },
      })
      vim.lsp.enable('pylsp')
    end
  },
  -- Statusline
  {
    "nvim-lualine/lualine.nvim",
    config = function()
      require("lualine").setup({
        options = {
          theme = "auto",
          component_separators = { left = '│', right = '│'},
          section_separators = { left = '', right = ''},
        }
      })
    end
  },
  -- Autocomplete
  {
    "saghen/blink.cmp",
    version = "*",
    opts = {}
  },
  -- Fuzzy Finder
  {
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    keys = {
      { "<leader>ff", "<cmd>FzfLua files<cr>", desc = "Find Files" },
      { "<leader>fg", "<cmd>FzfLua live_grep<cr>", desc = "Search Text" },
      { "<leader>fb", "<cmd>FzfLua buffers<cr>", desc = "Find Buffers" },
    },
    opts = {}
  },
  -- Debugger
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "mfussenegger/nvim-dap-python",
      "nvim-neotest/nvim-nio",
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")
      require("dap-python").setup("python")
      dapui.setup()
      vim.keymap.set("n", "<F5>", dap.continue, { desc = "DAP: Continue/Start" })
      vim.keymap.set("n", "<F10>", dap.step_over, { desc = "DAP: Step Over" })
      vim.keymap.set("n", "<F11>", dap.step_into, { desc = "DAP: Step Into" })
      vim.keymap.set("n", "<leader>b", dap.toggle_breakpoint, { desc = "DAP: Toggle Breakpoint" })
      dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
      dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
      dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end
    end
  }
})

-- 5. Auto-format Python on save with Ruff
vim.api.nvim_create_autocmd("BufWritePost", {
  pattern = "*.py",
  callback = function()
    local file = vim.fn.expand("%")
    vim.cmd("silent !ruff format " .. vim.fn.shellescape(file))
    vim.cmd("silent !ruff check --fix " .. vim.fn.shellescape(file))
    vim.cmd("edit!")
  end,
})

-- 6. Global LSP Keybinds
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local map = function(keys, func) vim.keymap.set("n", keys, func, { buffer = args.buf }) end
    map("gd", vim.lsp.buf.definition)
    map("K", vim.lsp.buf.hover)
    map("<leader>rn", vim.lsp.buf.rename)
    map("<leader>ca", vim.lsp.buf.code_action)
  end,
})
