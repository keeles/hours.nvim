local M = {}
local queries = require 'hours.queries'
local state = require 'hours.state'
local window = require 'hours.window'
local buffer = require 'hours.buffer'
local keymaps = require 'hours.keymaps'

-- open list of clients
function M.open_clients()
  local clients = queries.get_clients()
  state.read_only = true
  state.view = 'clients'
  state.title = 'clients'
  state.items = clients

  window.create()
  window.update_title()
  buffer.render()
  keymaps.attach()
end

function M.open_all()
  local all = queries.get_all()
  state.view = 'all'
  state.title = 'all'
  state.items = all

  window.create()
  window.update_title()
  buffer.render()
  keymaps.attach()
end

local menu = {
  { name = '[c] clients', action = M.open_clients },
  { name = '[s] start timer', action = print 'start_timer' },
  { name = '[t] view tasks', action = M.open_all },
}

-- Public function to open UI
function M.open()
  state.read_only = true
  state.view = 'hours'
  state.title = 'hours'
  state.items = menu

  window.create()
  window.update_title()
  buffer.render()
  keymaps.attach()
end

-- open tasks for client
---@param client string
function M.open_tasks(client)
  table.insert(state.stack, {
    view = 'clients',
    items = state.items,
    title = state.title,
  })

  local tasks = queries.get_tasks(client)
  state.read_only = true
  state.view = 'tasks'
  state.title = client .. ' tasks'
  state.items = tasks

  window.create()
  window.update_title()
  buffer.render()
  keymaps.attach()
end

-- Public function to reload config, for ease of developing
function M.reload()
  for k, _ in pairs(package.loaded) do
    if k:match '^hours' then
      package.loaded[k] = nil
    end
  end

  require 'hours'
end

return M
