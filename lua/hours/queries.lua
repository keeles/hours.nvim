local M = {}

local function get_db()
  local path = vim.fn.expand '~/.config/hours/hours.db'

  if vim.fn.filereadable(path) == 0 then
    error('Database not found at: ' .. path)
  end

  local sqlite = require 'sqlite.db'
  return sqlite:open(path)
end

local function close_db(db)
  if db:isopen() then
    db:close()
  end
end

function M.get_clients()
  local db = get_db()

  if not db:exists 'clients' then
    close_db(db)
    error 'Could not find table clients'
  end

  local rows = db:select('clients', { select = { 'name' } })
  close_db(db)

  return rows
end

---@param client string
function M.get_tasks(client)
  local db = get_db()

  if not db:exists 'tasks' then
    close_db(db)
    error 'Could not find table tasks'
  end

  local client_name = db:select('clients', { select = { 'id' }, where = { name = client } })
  local id = client_name[1].id

  local rows = db:select('tasks', {
    where = {
      client_id = id,
    },
    select = {
      'name',
      'minutes',
    },
  })
  close_db(db)

  return rows
end

function M.get_all()
  local db = get_db()

  if not db:exists 'tasks' then
    close_db(db)
    error 'Could not find table tasks'
  end

  local rows = db:eval [[
    SELECT clients.name AS client_name, tasks.name AS name, tasks.minutes
    FROM tasks
    JOIN clients ON tasks.client_id = clients.id
  ]]
  close_db(db)

  return rows
end

return M
