-- 自动记忆上次播放的文件
-- 直接启动 mpv（未传入任何文件）时，自动打开上次播放的视频，并配合 watch_later 回到上次观看位置

local mp = require("mp")
local utils = require("mp.utils")

local state_file = mp.command_native({ "expand-path", "~~/_cache/last_played.txt" })
local did_startup_check = false

local function is_url(path)
	return path:match("^[%a][%w%+%-%.]*://") ~= nil
end

local function is_pseudo_stream(path)
	return path:match("^av://") ~= nil
		or path:match("^memory://") ~= nil
		or path:match("^lavfi://") ~= nil
		or path:match("^null://") ~= nil
end

local function save_last_played()
	local path = mp.get_property("path")
	if not path or path == "" or is_pseudo_stream(path) then
		return
	end

	-- 忽略纯图片文件
	if mp.get_property_bool("current-tracks/video/image", false) then
		return
	end

	local full_path = path
	if not is_url(path) then
		local wd = mp.get_property("working-directory") or ""
		if wd ~= "" then
			full_path = utils.join_path(wd, path)
		end
	end

	local f = io.open(state_file, "wb")
	if f then
		f:write(full_path)
		f:close()
	end
end

local function load_last_played()
	local f = io.open(state_file, "rb")
	if not f then
		return nil
	end
	local content = f:read("*a")
	f:close()
	if not content then
		return nil
	end
	content = content:gsub("[\r\n]+$", "")
	if content == "" then
		return nil
	end
	return content
end

mp.register_event("start-file", function()
	did_startup_check = true
end)

mp.register_event("file-loaded", save_last_played)

-- 仅在空载启动（直接双击 mpv.exe）时自动加载上次文件
mp.add_timeout(0.05, function()
	if did_startup_check then
		return
	end
	did_startup_check = true

	if mp.get_property_number("playlist-count", 0) > 0 then
		return
	end
	if not mp.get_property_bool("idle-active", false) then
		return
	end

	local last_path = load_last_played()
	if not last_path then
		return
	end

	if not is_url(last_path) then
		local info = utils.file_info(last_path)
		if not info or not info.is_file then
			return
		end
	end

	mp.commandv("loadfile", last_path, "replace")
end)
