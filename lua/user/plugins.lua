vim.pack.add({
  "https://github.com/sainnhe/everforest.git",
  {
    src = "https://github.com/navarasu/onedark.nvim",
    version = "213c23ae45a04797572242568d5d51937181792d",
  },
  "https://github.com/nvim-treesitter/nvim-treesitter.git",
  "https://github.com/nvim-lua/plenary.nvim.git",
  {
    src = "https://github.com/nvim-neo-tree/neo-tree.nvim",
    version = vim.version.range("3"),
  },
  "https://github.com/MunifTanjim/nui.nvim",
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/nvim-telescope/telescope.nvim.git",
  {
    src = "https://github.com/lewis6991/gitsigns.nvim",
    version = "a462f416e2ce4744531c6256252dee99a7d34a83",
  },
  {
    src = "https://github.com/linrongbin16/gitlinker.nvim",
    version = "809a9a3b262f38cc2b9f606103e8c13b342be94b",
  },
})

-- Built-in optional plugins
vim.cmd.packadd("nvim.undotree")
vim.cmd.packadd("nvim.difftool")
