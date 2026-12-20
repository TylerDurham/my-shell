return {
  {'romgrk/barbar.nvim',
    dependencies = {
      'lewis6991/gitsigns.nvim', -- OPTIONAL: for git status
      'nvim-tree/nvim-web-devicons', -- OPTIONAL: for file icons
    },
    init = function() vim.g.barbar_auto_setup = false end,
    -- Track master: v1.9.1 (latest tag) breaks on Neovim 0.13, which removed
    -- BufModifiedSet. Fixed upstream in a4bef5b (#668); re-pin once it's tagged.
    version = false,
    config = function(_, opts)
      require("barbar").setup(opts)

      -- Barbar (tabs)
      map({"n", "v"}, "<tab>", ":BufferNext<cr>", { desc = "Barber: Next buffer"})
      map({"n", "v"}, "<s-tab>", ":BufferPrevious<cr>", { desc = "Barbar: Previous buffer"})
      map({"n", "v"}, "<leader>qq", ":BufferClose<cr>", { desc = "Barbar: Close current buffer"})
    end
  },
}
