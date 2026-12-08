local set = vim.opt

vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.markdown_recommended_style = 0

require("vim._core.ui2").enable({ enable = true }) -- `:h ui2` for more options

set.nu = true
set.relativenumber = true

set.tabstop = 4
set.scrolloff = 15
set.sidescrolloff = 15
set.shiftwidth = 4
set.softtabstop = 4
set.hlsearch = false
set.expandtab = true

set.showmode = false
set.splitbelow = true
set.splitright = true
set.cursorline = true
set.signcolumn = "yes"
set.winborder = "rounded"

-- Case-insensitive searching UNLESS \C or capital in search
set.smartcase = true
set.ignorecase = true

set.updatetime = 300
set.timeoutlen = 300

-- Better completion experience
set.completeopt = "menuone,noselect"

set.wrap = false
set.smartindent = true
set.termguicolors = true

set.backup = false
set.undofile = true
set.swapfile = false
set.undolevels = 10000
set.undodir = os.getenv("HOME") .. "/.vim/undodir"

-- disable blinking
set.guicursor = {
    "n-v-c:block", -- Normal, Visual, Command: block cursor (non-blinking)
    "i-ci-ve:ver25", -- Insert, Insert-command, Visual-excl: vertical bar
    "r-cr:hor20", -- Replace, Command Replace: horizontal bar
    "o:hor50", -- Operator-pending: horizontal bar
    "t:block", -- Terminal: block (non-blinking)
}
