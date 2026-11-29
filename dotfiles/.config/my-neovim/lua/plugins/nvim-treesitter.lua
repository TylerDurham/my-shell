-- https://github.com/nvim-treesitter/nvim-treesitter
local ensure_installed = {
  "bash",
  "css",
  "go",
  "gomod",
  "gosum",
  "gowork",
  "html",
  "javascript",
  "lua",
  "markdown",
  "markdown_inline",
  "python",
  "templ",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
}

return {
  'nvim-treesitter/nvim-treesitter',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    require('nvim-treesitter').setup()

    -- The `main` branch dropped the `ensure_installed` option -- parsers are
    -- installed explicitly instead. Without this nothing is ever installed, and
    -- anything that reads the syntax tree (e.g. nvim-dap-go's "debug nearest
    -- test") fails. Only install what's missing so startup stays fast.
    local ts = require('nvim-treesitter')
    local installed = ts.get_installed()
    local missing = vim.tbl_filter(function(lang)
      return not vim.tbl_contains(installed, lang)
    end, ensure_installed)

    if #missing > 0 then
      ts.install(missing)
    end

    -- On the main branch, highlighting isn't automatic: start it for every
    -- buffer whose language has an installed parser.
    vim.api.nvim_create_autocmd('FileType', {
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match) or args.match
        if vim.list_contains(ts.get_installed(), lang) then
          pcall(vim.treesitter.start, args.buf, lang)
        end
      end,
    })
  end,
}
