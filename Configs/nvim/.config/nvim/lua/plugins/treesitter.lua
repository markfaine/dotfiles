-- vim: foldmethod=marker foldlevel=1

-- Shared large-file guard
local is_large = function(buf)
  local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
  return ok and stats and stats.size and stats.size > (vim.g.large_file_threshold_bytes or 200 * 1024)
end

return {
  { -- nvim-treesitter core {{{1
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    opts = {
      ensure_installed = {
        'bash',
        'c',
        'diff',
        'html',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'query',
        'vim',
        'vimdoc',
        'regex',
        'yaml',
        'json',
        'toml',
        'python',
        'dockerfile',
        'hcl',
        'gitcommit',
        'gitignore',
        'git_rebase',
        'gitattributes',
        'git_config',
      },
    },
    config = function(_, opts)
      local ts = require('nvim-treesitter')
      ts.setup(opts)

      -- Install missing parsers on startup
      if opts.ensure_installed and #opts.ensure_installed > 0 then
        ts.install(opts.ensure_installed)
      end

      -- Enable native treesitter highlighting & indentation with large-file guard
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('user_treesitter_features', { clear = true }),
        callback = function(ev)
          if is_large(ev.buf) then
            vim.treesitter.stop(ev.buf)
            return
          end

          -- Start treesitter highlighting if a parser exists for this filetype
          if pcall(vim.treesitter.start, ev.buf) then
            -- Enable treesitter-based indentation
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
}
