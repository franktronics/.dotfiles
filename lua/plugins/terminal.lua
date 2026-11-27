local function toggle_lazygit()
  require('config.lazygit').toggle()
end

return {
  {
    'akinsho/toggleterm.nvim',
    version = '*',
    keys = {
      { '<leader>tt', '<cmd>ToggleTerm direction=float<cr>', mode = { 'n', 't' }, desc = '[T]oggle floating [T]erminal' },
      { '<leader>gg', toggle_lazygit, desc = 'Open Lazy[G]it' },
    },
    opts = {
      direction = 'float',
      start_in_insert = true,
      persist_size = true,
      float_opts = {
        border = 'single',
        width = terminal_width,
        height = terminal_height,
      },
    },
    config = function(_, opts)
      require('toggleterm').setup(opts)
      vim.api.nvim_create_user_command('LazyGit', toggle_lazygit, { desc = 'Open LazyGit in a floating terminal' })
    end,
  },
}
