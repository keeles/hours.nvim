local M = {}
local queries = require("hours.queries")
local state = require("hours.state")
local window = require("hours.window")
local buffer = require("hours.buffer")
local keymaps = require("hours.keymaps")

-- Public function to open UI
function M.open()
	local clients = queries.get_clients()
	state.view = "clients"
	state.title = "Clients"
	state.items = clients

	window.create()
	buffer.render()
	keymaps.attach()
end

---@param client string
function M.open_tasks(client)
	table.insert(state.stack, {
		view = "clients",
		items = state.items,
		title = state.title,
	})

	local tasks = queries.get_tasks(client)
	state.view = "tasks"
	state.title = client .. " tasks"
	state.items = tasks

	window.create()
	buffer.render()
	keymaps.attach()
end

-- Public function to reload config, for ease of developing
function M.reload()
	for k, _ in pairs(package.loaded) do
		if k:match("^hours") then
			package.loaded[k] = nil
		end
	end

	require("hours")
end

return M
