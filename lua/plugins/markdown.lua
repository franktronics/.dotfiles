return {
  {
    'iamcco/markdown-preview.nvim',
    ft = 'markdown',
    -- Downloads the pre-built bundle into app/bin. No yarn required.
    build = 'cd app && ./install.sh',
    init = function()
      vim.g.mkdp_auto_start = 0 -- never open a preview on its own
      vim.g.mkdp_auto_close = 1 -- close the page when the buffer is hidden
      vim.g.mkdp_refresh_slow = 0 -- refresh on cursor move, not only on save
      vim.g.mkdp_echo_preview_url = 1 -- print the local preview URL
      vim.g.mkdp_browser = '' -- use the default browser
    end,
    keys = {
      { '<leader>mp', '<cmd>MarkdownPreview<CR>', ft = 'markdown', desc = '[M]arkdown [P]review in browser' },
      { '<leader>mt', '<cmd>MarkdownPreviewToggle<CR>', ft = 'markdown', desc = '[M]arkdown preview [T]oggle' },
      { '<leader>ms', '<cmd>MarkdownPreviewStop<CR>', ft = 'markdown', desc = '[M]arkdown preview [S]top' },
    },
  },
}
