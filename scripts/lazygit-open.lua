local path = vim.fn.fnamemodify(arg[1], ':p')
local channel = vim.fn.sockconnect('pipe', vim.env.NVIM, { rpc = true })
vim.rpcrequest(channel, 'nvim_exec_lua', "require('config.lazygit').open(...) ", { path })
vim.fn.chanclose(channel)
