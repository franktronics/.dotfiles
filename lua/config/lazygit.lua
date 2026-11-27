local M = {}
local terminal

function M.toggle()
  if not terminal then
    local config_dir = vim.fn.systemlist({ 'lazygit', '--print-config-dir' })[1]
    local config = vim.env.LG_CONFIG_FILE
    if not config or config == '' then config = config_dir .. '/config.yml' end
    local overlay = vim.fn.stdpath('config') .. '/lazygit/nvim.yml'

    terminal = require('toggleterm.terminal').Terminal:new {
      cmd = 'lazygit',
      direction = 'float',
      hidden = true,
      env = {
        TERM = 'xterm-256color',
        LG_CONFIG_FILE = config .. ',' .. overlay,
        LAZYGIT_NVIM_HELPER = vim.fn.stdpath('config') .. '/scripts/lazygit-open.lua',
      },
      float_opts = {
        border = 'double',
        width = function() return math.min(math.floor(vim.o.columns * 0.8), 180) end,
        height = function() return math.min(math.floor(vim.o.lines * 0.8), 80) end,
      },
    }
  end
  terminal:toggle()
end

function M.open(path)
  if vim.fn.filereadable(path) ~= 1 then
    vim.notify('Cannot open file: ' .. path, vim.log.levels.WARN)
    return
  end
  if terminal then terminal:close() end
  vim.cmd.edit({ args = { path }, mods = { hide = true } })
end

return M
