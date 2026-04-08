local M = {}
local state = require("hours.state")

-- Format Minutes
local function format_minutes(mins)
	local h = math.floor(mins / 60)
	local m = mins % 60
	return string.format("%d hours %02dm", h, m)
end

-- Render list
function M.render()
	local lines = {}

	for _, row in ipairs(state.items) do
		local line = row.name

		if row.minutes then
			line = string.format("%-30s %s", row.name, format_minutes(row.minutes))
		end

		table.insert(lines, line)
	end

	vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, lines)
end

return M
