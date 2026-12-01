--- @sync entry

local command_for = ya.sync(function(st, name)
	local list = st.lists and st.lists[name]
	return list and list[st.indices[name] or 1]
end)
local M = {}

function M:setup(lists)
	self.lists, self.indices = lists, {}
end

local function cycle_layout(st)
	local ratio = rt.mgr.ratio
	if not st.normal then
		st.normal = { ratio[1], ratio[2], ratio[3] }
		rt.mgr.ratio = { ratio[1], ratio[2], 0 }
	elseif ratio[3] == 0 then
		rt.mgr.ratio = { 0, 0, 1 }
	else
		rt.mgr.ratio = st.normal
		st.normal = nil
	end
	ya.emit("app:resize", {})
end

local function cycle_renderer(st)
	local file = cx.active.current.hovered
	if not file then
		return
	end

	for _, rule in pairs(rt.plugin.previewers:match { file = file, mime = file:mime() or "" }) do
		local name = rule.name == "preview-cycle" and rule.args[1]
		local list = name and st.lists and st.lists[name]
		if list and #list > 1 then
			st.indices[name] = (st.indices[name] or 1) % #list + 1
			ya.emit("peek", { 0, force = true, only_if = file.url })
		end
		break
	end
end

function M:entry(job)
	if job.args[1] == "layout" then
		cycle_layout(self)
	elseif job.args[1] == "renderer" then
		cycle_renderer(self)
	end
end

function M:peek(job)
	local name = job.args[1]
	local command = command_for(name)
	if not command then
		return ya.preview_widget(job, ui.Text("Unknown or empty preview list: " .. (name or "(missing)")):area(job.area))
	end

	job.args = { command }
	require("piper"):peek(job)
end

function M:seek(job) require("code"):seek(job) end

return M
