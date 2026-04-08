local M = {}
local state = require("hours.state")
local window = require("hours.window")

-- Close Window
local function close()
	if state.win and vim.api.nvim_win_is_valid(state.win) then
		vim.api.nvim_win_close(state.win, true)
	end
end

local function select_item()
	local cursor = vim.api.nvim_win_get_cursor(state.win)
	local line = cursor[1]

	if line > #state.items then
		return
	end
	local selection = state.items[line]

	close()

	-- Show in command area (status like feedback)
	vim.api.nvim_echo({ { "Selected: " .. selection.name, "Normal" } }, false, {})

	--TODO: better way?
	require("hours").open_tasks(selection.name)
end

-- Attach keymap to buffer
function M.attach()
	local opts = { buffer = state.buf, nowait = true }

	-- selection
	vim.keymap.set("n", "<CR>", select_item, opts)

	-- previous
	vim.keymap.set("n", "b", window.previous, { buffer = state.buf })

	-- close
	vim.keymap.set("n", "<Esc>", close, opts)
	vim.keymap.set("n", "q", close, opts)
end

return M
