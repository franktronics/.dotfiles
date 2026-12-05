vim.loader.enable()

if vim.env.SSH_TTY then
  vim.g.clipboard = 'osc52'
end

require 'config.options'
require 'config.keymaps'
require 'config.navigation'
require 'config.autocmds'
require 'config.lazy'
