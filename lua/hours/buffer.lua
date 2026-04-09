local M = {}
local state = require 'hours.state'

-- Format Minutes
local function format_minutes(mins)
  local h = math.floor(mins / 60)
  local m = mins % 60
  return string.format('%d hours %02dm', h, m)
end

-- Render list
function M.render()
  local lines = {}

  -- calculate max widths from actual data
  local max_client = 0
  local max_name = 0
  for _, row in ipairs(state.items) do
    if row.client_name then
      max_client = math.max(max_client, #row.client_name)
    end
    max_name = math.max(max_name, #row.name)
  end

  for _, row in ipairs(state.items) do
    local line = row.name
    if row.minutes then
      if row.client_name then
        line = string.format('%-' .. max_client .. 's  %-' .. max_name .. 's  %s', row.client_name, row.name, format_minutes(row.minutes))
      else
        line = string.format('%-' .. max_name .. 's  %s', row.name, format_minutes(row.minutes))
      end
    end
    table.insert(lines, line)
  end

  vim.bo[state.buf].modifiable = true
  vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, lines)
  vim.bo[state.buf].modifiable = false
end

return M
