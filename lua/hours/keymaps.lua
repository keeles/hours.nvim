local M = {}
local state = require 'hours.state'
local window = require 'hours.window'

-- Close Window
local function close()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_close(state.win, true)
  end

  state.win = nil
  state.buf = nil
end

local function select_item()
  local line = vim.api.nvim_win_get_cursor(state.win)[1]
  local selection = state.items[line]
  print(selection.name)

  if not selection then
    return
  end

  if selection.action then
    selection.action()
    return
  end

  if state.view == 'clients' then
    --TODO: better way?
    require('hours').open_tasks(selection.name)
  end
end

-- Attach keymap to buffer
function M.attach()
  if state.mapped and state.read_only then
    return
  end

  local opts = { buffer = state.buf, nowait = true }

  vim.keymap.set('n', '<CR>', select_item, opts)
  vim.keymap.set('n', 'q', close, opts)
  vim.keymap.set('n', '<Esc>', close, opts)
  vim.keymap.set('n', 'b', window.previous, opts)

  -- buffer read only
  if state.read_only then
    vim.keymap.set('n', 'i', '<NOP>', { buffer = state.buf })
    vim.keymap.set('n', 'I', '<NOP>', { buffer = state.buf })
    vim.keymap.set('n', 'a', '<NOP>', { buffer = state.buf })
    vim.keymap.set('n', 'A', '<NOP>', { buffer = state.buf })
    vim.keymap.set('n', 'o', '<NOP>', { buffer = state.buf })
    vim.keymap.set('n', 'O', '<NOP>', { buffer = state.buf })
  elseif not state.read_only then
    vim.keymap.set('n', 'i', '<NOP>', { buffer = 0 })
    vim.keymap.set('n', 'I', '<NOP>', { buffer = 0 })
    vim.keymap.set('n', 'a', '<NOP>', { buffer = 0 })
    vim.keymap.set('n', 'A', '<NOP>', { buffer = 0 })
    vim.keymap.set('n', 'o', '<NOP>', { buffer = 0 })
    vim.keymap.set('n', 'O', '<NOP>', { buffer = 0 })
  end

  state.mapped = true
end

return M
