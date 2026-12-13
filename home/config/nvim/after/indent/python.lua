-- Indent: inside a multi-line string, indent relative to the line that opens it
-- instead of aligning on the opening parenthesis (builtin python#GetIndent).
_G.flake_python_indent = function()
  local lnum = vim.v.lnum
  local ok, parser = pcall(vim.treesitter.get_parser, 0, "python")
  if ok and parser then
    parser:parse()
    local line = vim.fn.getline(lnum)
    local col = #line:match("^%s*")
    local node = vim.treesitter.get_node({ bufnr = 0, pos = { lnum - 1, col }, ignore_injections = true })
    while node and node:type() ~= "string" do
      node = node:parent()
    end
    if node then
      local srow, scol, erow = node:range()
      if srow < lnum - 1 then
        local open = srow + 1
        local base = vim.fn.indent(open)
        -- Docstring-like string (opens the line): keep its indent, else one level deeper.
        local body = scol == base and base or base + vim.fn.shiftwidth()
        if erow == lnum - 1 and line:match("^%s*[\"']") then
          return base
        end
        local prev = vim.fn.prevnonblank(lnum - 1)
        if prev <= open then
          return body
        end
        return vim.fn.indent(prev)
      end
    end
  end
  return vim.fn["python#GetIndent"](lnum)
end

vim.opt_local.indentexpr = "v:lua.flake_python_indent()"
