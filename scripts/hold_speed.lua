-- 短按右方向键：快进 5 秒（保留原 mpv-lazy 行为）
-- 长按右方向键：2 倍速播放，松开后恢复原播放速度

local mp = require("mp")

local HOLD_DELAY = 0.25   -- 长按判定阈值（秒）
local HOLD_SPEED = 2.0    -- 长按时的播放倍速
local SEEK_STEP = 5       -- 短按时的快进秒数

local is_holding = false
local hold_timer = nil
local orig_speed = nil

local function stop_hold()
	if hold_timer then
		hold_timer:kill()
		hold_timer = nil
	end
	if is_holding then
		is_holding = false
		local target = orig_speed or 1
		orig_speed = nil
		mp.set_property_number("speed", target)
		mp.osd_message("", 0)
		mp.commandv("script-message-to", "uosc", "flash-elements", "speed")
	end
end

local function on_right_key(tbl)
	local evt = tbl.event

	if evt == "down" then
		if hold_timer then
			hold_timer:kill()
			hold_timer = nil
		end
		is_holding = false
		hold_timer = mp.add_timeout(HOLD_DELAY, function()
			hold_timer = nil
			is_holding = true
			orig_speed = mp.get_property_number("speed", 1)
			mp.set_property_number("speed", HOLD_SPEED)
			mp.osd_message(string.format("▶▶ %gx 播放中", HOLD_SPEED), 9999)
			mp.commandv("script-message-to", "uosc", "flash-elements", "speed")
		end)
	elseif evt == "up" then
		if is_holding then
			stop_hold()
		else
			if hold_timer then
				hold_timer:kill()
				hold_timer = nil
			end
			mp.commandv("seek", SEEK_STEP)
			mp.commandv("script-message-to", "uosc", "flash-elements", "timeline")
		end
	elseif evt == "press" then
		mp.commandv("seek", SEEK_STEP)
		mp.commandv("script-message-to", "uosc", "flash-elements", "timeline")
	end
end

-- 窗口失去焦点时自动恢复原速，避免切换窗口后卡在倍速状态
mp.observe_property("focused", "bool", function(_, focused)
	if focused == false and (is_holding or hold_timer) then
		stop_hold()
	end
end)

mp.add_key_binding(nil, "right_hold", on_right_key, { complex = true })
