local M = {}
local queries = require("hours.queries")

-- Keep references so we can close later
local state = {
	buf = nil,
	win = nil,
	title = "Hours", -- default title
	items = {},
}

-- Create floating window
local function create_window()
	local width = 60
	local height = #state.items

	if height == 0 then
		height = 1
	end

	local row = math.floor((vim.o.lines - height) / 2)
	local col = math.floor((vim.o.columns - width) / 2)

	local buf = vim.api.nvim_create_buf(false, true)

	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height + 2,
		row = row,
		col = col,
		style = "minimal",
		border = "rounded",
	})

	state.buf = buf
	state.win = win
end

-- Format Minutes
local function format_minutes(mins)
	local h = math.floor(mins / 60)
	local m = mins % 60
	return string.format("%d hours %02dm", h, m)
end

-- Render list
local function render()
	local lines = {}

	-- Header
	table.insert(lines, state.title)
	table.insert(lines, string.rep("─", 60)) -- separator

	for _, row in ipairs(state.items) do
		local line = row.name

		if row.minutes then
			line = string.format("%-30s %s", row.name, format_minutes(row.minutes))
		end

		table.insert(lines, line)
	end

	vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, lines)
end

-- Close Window
local function close()
	if state.win and vim.api.nvim_win_is_valid(state.win) then
		vim.api.nvim_win_close(state.win, true)
	end
end

-- Handle Selection
local HEADER_LINES = 2

local function select_item()
	local cursor = vim.api.nvim_win_get_cursor(state.win)
	local line = cursor[1] - HEADER_LINES

	if line < 1 then
		return -- ignore header selection
	end

	local selection = state.items[line]

	close()

	-- Show in command area (status like feedback)
	vim.api.nvim_echo({ { "Selected: " .. selection.name, "Normal" } }, false, {})
	M.open_tasks(selection.name)
end

-- Attach keymap to buffer
local function attach_mappings()
	local opts = { buffer = state.buf, nowait = true }

	-- place cursor below header
	vim.api.nvim_win_set_cursor(state.win, { HEADER_LINES + 1, 0 })

	-- selection
	vim.keymap.set("n", "<CR>", select_item, opts)

	-- close
	vim.keymap.set("n", "<Esc>", close, opts)
	vim.keymap.set("n", "q", close, opts)
end

-- Public function to open UI
function M.open()
	local clients = queries.get_clients()
	state.title = "Clients"
	state.items = clients

	create_window()
	render()
	attach_mappings()
end

---@param client string
function M.open_tasks(client)
	local tasks = queries.get_tasks(client)
	state.title = string.format("%-30s %s", client .. " tasks", "time")
	state.items = tasks

	create_window()
	render()
	attach_mappings()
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
