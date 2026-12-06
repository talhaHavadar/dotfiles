local M = {}

-- Markdown constructs that must not be re-wrapped
local nowrap_nodes = {
    fenced_code_block = true,
    indented_code_block = true,
    pipe_table = true,
    html_block = true,
    atx_heading = true,
    setext_heading = true,
    link_reference_definition = true,
    minus_metadata = true,
    plus_metadata = true,
}

local function is_nowrap_line(buf, row, line)
    local col = #(line:match("^%s*") or "")
    local ok, node = pcall(vim.treesitter.get_node, { bufnr = buf, pos = { row, col } })
    if not ok then
        return false
    end
    while node do
        if nowrap_nodes[node:type()] then
            return true
        end
        node = node:parent()
    end
    return false
end

-- Hard-wrap lines longer than 'textwidth' (only buffers that auto-wrap text)
function M.wrap_long_lines(buf)
    local tw = vim.bo[buf].textwidth
    if tw <= 0 or not vim.bo[buf].formatoptions:find("t", 1, true) then
        return
    end

    local is_markdown = vim.bo[buf].filetype == "markdown"
    if is_markdown then
        local ok, parser = pcall(vim.treesitter.get_parser, buf, "markdown")
        if ok and parser then
            pcall(parser.parse, parser)
        end
    end

    local rows = {}
    for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
        if vim.fn.strdisplaywidth(line) > tw and not (is_markdown and is_nowrap_line(buf, i - 1, line)) then
            table.insert(rows, i)
        end
    end
    if #rows == 0 then
        return
    end

    vim.api.nvim_buf_call(buf, function()
        local view = vim.fn.winsaveview()
        for i = #rows, 1, -1 do                     -- bottom-up so earlier line numbers stay valid
            vim.api.nvim_win_set_cursor(0, { rows[i], 0 })
            vim.cmd("silent keepjumps normal! gww") -- gw ignores formatexpr/formatprg
        end
        vim.fn.winrestview(view)
    end)
end

return M
