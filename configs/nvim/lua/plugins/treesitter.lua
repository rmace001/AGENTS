return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false, -- nvim-treesitter does not support lazy-loading.
  build = ':TSUpdate', -- Keep parsers in sync when the plugin updates.
  config = function()
    -- Install only the language you had configured; add more when needed.
    require('nvim-treesitter').install({ 'lua' })

    -- Neovim provides highlighting; enable it for files with a Lua parser.
    vim.api.nvim_create_autocmd('FileType', {
      pattern = 'lua',
      callback = function(args)
        vim.treesitter.start(args.buf)
        -- Tree-sitter indentation is experimental upstream.
        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end,
    })
  end,
}
