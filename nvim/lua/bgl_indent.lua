-- Indentation for boardgame-lang (bgl)
local M = {}

-- How far back to look for the start of a statement
local MAX_LINES = 50

--- The line without comment. Texts are blanked out, so their content is never mistaken for code.
local function code(lnum)
  local line = vim.fn.getline(lnum):gsub('"[^"]*"', function(text)
    return ("x"):rep(#text)
  end)
  return (line:gsub("#.*", ""):gsub("%s+$", ""))
end

local function previous_code_line(lnum)
  repeat
    lnum = vim.fn.prevnonblank(lnum - 1)
  until lnum == 0 or code(lnum) ~= ""
  return lnum
end

--- Columns of the parentheses that are still open after this line, given those open before it
local function open_parens(line, open)
  for column, char in line:gmatch("()([()])") do
    if char == "(" then
      table.insert(open, column)
    else
      table.remove(open)
    end
  end
  return open
end

--- The first line of the statement that `lnum` belongs to, and the parentheses open after `lnum`
local function statement(lnum)
  local lines = { lnum }
  for _ = 1, MAX_LINES do
    local previous = previous_code_line(lines[1])
    if previous == 0 or vim.fn.indent(previous) == 0 and code(previous):find("^===") then
      break
    end
    table.insert(lines, 1, previous)
    if code(previous):find(":$") then
      break
    end
  end

  local start, open, continues = lnum, {}, false
  for _, line in ipairs(lines) do
    if not continues then
      start = line
    end
    open = open_parens(code(line), open)
    continues = #open > 0 or code(line):find("[,|]$") ~= nil
  end
  return start, open, continues
end

--- `else` belongs to the closest `if` or `case` that is further out.
local function else_indent(previous)
  local level = math.huge
  local lnum = previous
  while lnum > 0 do
    local indent = vim.fn.indent(lnum)
    if indent < level then
      level = indent
      local text = vim.trim(code(lnum))
      if text:find("^if%f[^%w_]") or text:find("^else%s+if%f[^%w_]") then
        return indent
      elseif text:find("^case%f[^%w_]") then
        return indent + 2
      elseif indent == 0 then
        break
      end
    end
    lnum = previous_code_line(lnum)
  end
  return -1
end

--- Where a block ends can't be known, so lines keep their indentation (-1) unless it is clear.
function M.get(lnum)
  local previous = previous_code_line(lnum)
  if previous == 0 then
    return -1
  end

  local start, open, continues = statement(previous)
  if continues then
    if #open > 0 then
      -- right behind the parenthesis, unless it is aligned further right, such as with a `where`
      local aligned = vim.trim(vim.fn.getline(lnum)) ~= "" and vim.fn.indent(lnum) > open[#open]
      return aligned and -1 or open[#open]
    end
    local first = code(start)
    local _, prefix = first:find("^%s*[%w_.]+%s*[:=]%s*")
    return prefix or vim.fn.indent(start) + 2
  end

  if vim.fn.getline(lnum):find("^%s*else%f[^%w_]") then
    return else_indent(previous)
  end
  if code(previous):find(":$") then
    return vim.fn.indent(start) + 2
  end
  if start ~= previous and vim.fn.getline(lnum):find("^%s*$") then
    return vim.fn.indent(start) -- back from a continued line
  end
  return -1
end

return M
