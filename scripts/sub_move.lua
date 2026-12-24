-- 使用 W/A/S/D 调整字幕上下左右位置
-- W/S: 调整 sub-pos（上下）
-- A/D: 联动调整 sub-align-x 与 sub-margin-x（左右平滑移动，0 为居中）

local mp = require("mp")

local DEFAULT_MARGIN_X = 19
local MAX_STEP_X = 11          -- -11(最左) .. 0(居中) .. +11(最右)
local STEP_MARGIN = 20         -- 每档边距步长
local BASE_MARGIN = 220        -- 刚离开居中时的基准边距（第1档 = 200，第11档 = 0）

local pos_x = 0

local function sync_from_props()
	local align = mp.get_property("sub-align-x", "center")
	local margin = mp.get_property_number("sub-margin-x", DEFAULT_MARGIN_X)
	if align == "left" then
		local step = math.floor((BASE_MARGIN - margin) / STEP_MARGIN + 0.5)
		if step < 1 then step = 1 end
		if step > MAX_STEP_X then step = MAX_STEP_X end
		pos_x = -step
	elseif align == "right" then
		local step = math.floor((BASE_MARGIN - margin) / STEP_MARGIN + 0.5)
		if step < 1 then step = 1 end
		if step > MAX_STEP_X then step = MAX_STEP_X end
		pos_x = step
	else
		pos_x = 0
	end
end

local function apply_x()
	if pos_x == 0 then
		mp.set_property("sub-align-x", "center")
		mp.set_property_number("sub-margin-x", DEFAULT_MARGIN_X)
		mp.osd_message("字幕水平位置：居中", 1.2)
	elseif pos_x < 0 then
		local margin = math.max(0, BASE_MARGIN - (-pos_x) * STEP_MARGIN)
		mp.set_property("sub-align-x", "left")
		mp.set_property_number("sub-margin-x", margin)
		mp.osd_message(string.format("字幕水平位置：左偏 %d", -pos_x), 1.2)
	else
		local margin = math.max(0, BASE_MARGIN - pos_x * STEP_MARGIN)
		mp.set_property("sub-align-x", "right")
		mp.set_property_number("sub-margin-x", margin)
		mp.osd_message(string.format("字幕水平位置：右偏 %d", pos_x), 1.2)
	end
end

local function move_x(delta)
	sync_from_props()
	pos_x = pos_x + delta
	if pos_x < -MAX_STEP_X then pos_x = -MAX_STEP_X end
	if pos_x > MAX_STEP_X then pos_x = MAX_STEP_X end
	apply_x()
end

local function move_y(delta)
	mp.commandv("add", "sub-pos", delta)
	local pos_y = mp.get_property_number("sub-pos", 100)
	mp.osd_message(string.format("字幕垂直位置：%d", math.floor(pos_y + 0.5)), 1.2)
end

mp.register_event("file-loaded", sync_from_props)

mp.add_key_binding(nil, "sub_up", function() move_y(-1) end, { repeatable = true })
mp.add_key_binding(nil, "sub_down", function() move_y(1) end, { repeatable = true })
mp.add_key_binding(nil, "sub_left", function() move_x(-1) end, { repeatable = true })
mp.add_key_binding(nil, "sub_right", function() move_x(1) end, { repeatable = true })
