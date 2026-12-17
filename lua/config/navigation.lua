-- Ctrl-Alt-h/j/k/l moves between splits, then tmux panes, then Hyprland windows.
-- On Hyprland, SUPER-h/j/k/l is translated into these keys.
local script = vim.fn.stdpath 'config' .. '/scripts/nav.sh'
local directions = { h = 'l', j = 'd', k = 'u', l = 'r' }

local function navigate(key)
  local win = vim.api.nvim_get_current_win()
  local floating = vim.api.nvim_win_get_config(win).relative ~= ''

  if not floating then
    vim.cmd.wincmd(key)
    if vim.api.nvim_get_current_win() ~= win then
      if vim.api.nvim_get_mode().mode:match '^[it]' then
        vim.cmd.stopinsert()
      end
      return
    end
  end

  local cmd = { script, directions[key] }
  if vim.env.TMUX then
    table.insert(cmd, vim.env.TMUX_PANE)
  end
  vim.system(cmd)
end

for key in pairs(directions) do
  vim.keymap.set({ 'n', 'x', 'i', 't' }, '<C-M-' .. key .. '>', function() navigate(key) end, { desc = 'Navigate ' .. key })
end

-- Let Hyprland recognise this window. Inside tmux, tmux sets the title instead.
if not vim.env.TMUX and not vim.env.SSH_CONNECTION then
  vim.o.title = true
  vim.o.titlestring = '%t - nvim [nav]'
end
