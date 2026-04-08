local M = {}
local state = require("hours.state")
local buffer = require("hours.buffer")

-- Create floating window
function M.create()
	if state.win and vim.api.nvim_win_is_valid(state.win) then
		return -- reuse existing window
	end

	local width = 60
	local height = math.max(#state.items, 4)

	local row = math.floor((vim.o.lines - height) / 2)
	local col = math.floor((vim.o.columns - width) / 2)

	local buf = vim.api.nvim_create_buf(false, true)

	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = row,
		col = col,
		style = "minimal",
		border = "rounded",
		title = " " .. (state.title or "Hours") .. " ",
		title_pos = "center", -- try "left" or "right" too
	})

	state.buf = buf
	state.win = win
end

function M.update_title()
	if state.win and vim.api.nvim_win_is_valid(state.win) then
		vim.api.nvim_win_set_config(state.win, {
			title = " " .. (state.title or "Hours") .. " ",
		})
	end
end

function M.previous()
	local prev = table.remove(state.stack)
	if not prev then
		return
	end

	state.view = prev.view
	state.title = prev.title
	state.items = prev.items

	M.create()
	buffer.render()
end

return M
