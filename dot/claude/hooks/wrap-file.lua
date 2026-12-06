local file = arg[1]
local width = tonumber(arg[2]) or 80

vim.opt.rtp:prepend(vim.env.NVIM_CONFIG_DIR)
vim.cmd.edit(vim.fn.fnameescape(file))

local buf = vim.api.nvim_get_current_buf()
vim.bo[buf].filetype = vim.filetype.match({ buf = buf, filename = file }) or ""
vim.bo[buf].textwidth = width
vim.bo[buf].formatoptions = vim.bo[buf].formatoptions .. "t"

require("wrap").wrap_long_lines(buf)

if vim.bo[buf].modified then
    vim.cmd("silent write")
end
