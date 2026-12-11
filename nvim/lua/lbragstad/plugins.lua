-- Plugin management uses lazy.nvim. The playbook clones lazy.nvim into
-- stdpath("data")/lazy/lazy.nvim, so this file does not clone it. Keep the
-- clone code for the case where nvim starts outside the playbook.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  -- --filter=blob:none makes a partial clone: git downloads file contents
  -- only when nvim needs them, so the clone stays small.
  vim.fn.system {
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  }
end
-- The playbook clones the default branch, so stay on a branch checkout here
-- too: a tag or detached checkout makes lazy's lockfile writer find no branch
-- for itself and fail.
vim.opt.rtp:prepend(lazypath)

require("lazy").setup {
  -- Load every plugin at startup, the way packer "start" plugins loaded
  -- before. cmp.lua and lsp/init.lua require their plugins at startup and
  -- are not written for lazy loading.
  defaults = { lazy = false },
  change_detection = { notify = false },
  spec = {
    { "nvim-lua/popup.nvim" }, -- Popup API implementation for neovim
    { "nvim-lua/plenary.nvim" }, -- Lua functions that many plugins use

    -- Completion plugins and snippets
    { "hrsh7th/nvim-cmp" },
    { "hrsh7th/cmp-buffer" },
    { "hrsh7th/cmp-path" },
    { "hrsh7th/cmp-cmdline" },
    { "hrsh7th/cmp-nvim-lsp" },
    { "saadparwaiz1/cmp_luasnip" },
    { "L3MON4D3/LuaSnip" },
    { "rafamadriz/friendly-snippets" },

    -- Telescope
    { "nvim-telescope/telescope.nvim" },

    -- LSP plugins
    { "ray-x/lsp_signature.nvim" },
    { "williamboman/mason.nvim" },
    { "williamboman/mason-lspconfig.nvim" },
    { "neovim/nvim-lspconfig" },

    -- Syntax highlighting. The playbook installs the parsers with the
    -- tree-sitter CLI.
    { "nvim-treesitter/nvim-treesitter" },

    -- File explorer. nvim-web-devicons is listed as its own spec because
    -- both nvim-tree and barbar need it; under packer it appeared twice, as
    -- the "requires" entry of each. The nvim-tree setup call moves the
    -- config function over unchanged from the old packer spec.
    { "kyazdani42/nvim-web-devicons" }, -- File icons for nvim-tree and barbar
    {
      "kyazdani42/nvim-tree.lua",
      config = function()
        require("nvim-tree").setup {
          actions = {
            open_file = {
              window_picker = {
                enable = false,
              },
            },
          },
        }
      end,
    },

    -- Tabline
    { "romgrk/barbar.nvim" },
  },
}
