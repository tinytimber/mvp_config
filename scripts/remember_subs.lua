-- 自动记忆每个视频手动加载的外挂字幕（包括跨目录拖入/导入的字幕）以及选中状态
-- 配合 mpv.conf 中的 sub-auto=all 和 watch-later-options，确保重启后字幕配置不丢失

local mp = require("mp")
local utils = require("mp.utils")

local db_path = mp.command_native({ "expand-path", "~~/_cache/saved_subs.json" })
local MAX_ENTRIES = 200

local current_video = nil
local restoring = false
local save_timer = nil

local function is_url(path)
	return path:match("^[%a][%w%+%-%.]*://") ~= nil
end

local function is_pseudo_stream(path)
	return path:match("^av://") ~= nil
		or path:match("^memory://") ~= nil
		or path:match("^lavfi://") ~= nil
		or path:match("^null://") ~= nil
end

local function resolve_path(path)
	if not path or path == "" then
		return nil
	end
	if is_url(path) then
		return path
	end
	local wd = mp.get_property("working-directory") or ""
	if wd ~= "" then
		return utils.join_path(wd, path)
	end
	return path
end

local function norm_key(path)
	if not path then
		return ""
	end
	return path:gsub("/", "\\"):lower()
end

local function read_db()
	local f = io.open(db_path, "rb")
	if not f then
		return {}
	end
	local raw = f:read("*a")
	f:close()
	if not raw or raw == "" then
		return {}
	end
	local ok, data = pcall(utils.parse_json, raw)
	if ok and type(data) == "table" then
		return data
	end
	return {}
end

local function write_db(data)
	-- 限制条目数量，避免缓存无限增长
	local keys = {}
	for k, v in pairs(data) do
		if type(v) == "table" then
			table.insert(keys, { k = k, ts = v.updated or 0 })
		end
	end
	if #keys > MAX_ENTRIES then
		table.sort(keys, function(a, b) return a.ts < b.ts end)
		for i = 1, (#keys - MAX_ENTRIES) do
			data[keys[i].k] = nil
		end
	end

	local ok, raw = pcall(utils.format_json, data)
	if not ok or not raw then
		return
	end
	local f = io.open(db_path, "wb")
	if f then
		f:write(raw)
		f:close()
	end
end

local function save_current_subs()
	if not current_video or restoring then
		return
	end

	local tracks = mp.get_property_native("track-list", {})
	local sid = mp.get_property_number("sid", 0)
	local sec_sid = mp.get_property_number("secondary-sid", 0)

	local externals = {}
	local seen = {}
	local selected_ext = nil
	local secondary_ext = nil

	for _, t in ipairs(tracks) do
		if t.type == "sub" and t.external and t["external-filename"] then
			local full = resolve_path(t["external-filename"])
			if full then
				local nk = norm_key(full)
				if not seen[nk] then
					seen[nk] = true
					table.insert(externals, full)
				end
				if t.id == sid then
					selected_ext = full
				end
				if t.id == sec_sid then
					secondary_ext = full
				end
			end
		end
	end

	local db = read_db()
	local key = norm_key(current_video)

	if #externals == 0 then
		if db[key] ~= nil then
			db[key] = nil
			write_db(db)
		end
		return
	end

	db[key] = {
		video = current_video,
		externals = externals,
		selected = selected_ext,
		secondary = secondary_ext,
		updated = os.time(),
	}
	write_db(db)
end

local function schedule_save()
	if not current_video or restoring then
		return
	end
	if save_timer then
		save_timer:kill()
	end
	save_timer = mp.add_timeout(0.25, function()
		save_timer = nil
		save_current_subs()
	end)
end

local function find_loaded_ext_id(target_path)
	local target_norm = norm_key(target_path)
	local tracks = mp.get_property_native("track-list", {})
	for _, t in ipairs(tracks) do
		if t.type == "sub" and t.external and t["external-filename"] then
			local full = resolve_path(t["external-filename"])
			if full and norm_key(full) == target_norm then
				return t.id
			end
		end
	end
	return nil
end

local function restore_subs_for_current()
	if not current_video then
		return
	end

	local db = read_db()
	local entry = db[norm_key(current_video)]
	if not entry or type(entry.externals) ~= "table" or #entry.externals == 0 then
		return
	end

	restoring = true

	for _, sub_path in ipairs(entry.externals) do
		if type(sub_path) == "string" and sub_path ~= "" then
			local already_id = find_loaded_ext_id(sub_path)
			if not already_id then
				local exists = is_url(sub_path)
				if not exists then
					local info = utils.file_info(sub_path)
					exists = (info ~= nil and info.is_file == true)
				end
				if exists then
					local flag = (entry.selected and norm_key(entry.selected) == norm_key(sub_path)) and "select" or "auto"
					mp.commandv("sub-add", sub_path, flag)
				end
			end
		end
	end

	-- 确保主/副外挂字幕选中状态恢复
	if entry.selected then
		local sel_id = find_loaded_ext_id(entry.selected)
		if sel_id then
			mp.set_property_number("sid", sel_id)
		end
	end
	if entry.secondary then
		local sec_id = find_loaded_ext_id(entry.secondary)
		if sec_id then
			mp.set_property_number("secondary-sid", sec_id)
		end
	end

	restoring = false
end

mp.register_event("file-loaded", function()
	local path = mp.get_property("path")
	if not path or path == "" or is_pseudo_stream(path) then
		current_video = nil
		return
	end
	if mp.get_property_bool("current-tracks/video/image", false) then
		current_video = nil
		return
	end

	current_video = resolve_path(path)
	restore_subs_for_current()
end)

mp.register_event("end-file", function()
	if save_timer then
		save_timer:kill()
		save_timer = nil
	end
	current_video = nil
end)

mp.observe_property("track-list", "native", schedule_save)
mp.observe_property("sid", "native", schedule_save)
mp.observe_property("secondary-sid", "native", schedule_save)
