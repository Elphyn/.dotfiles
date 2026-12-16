local laptop = { output = "eDP-1", mode = "2560x1440@165", position = "0x0", scale = 1.6 }

local internal = laptop.output

hl.monitor(laptop)

-- external monitor, matched by description so it works on any port
hl.monitor({
	output = "desc:Xiaomi Corporation Mi Monitor 7041120035143",
	mode = "2560x1440@165",
	position = "auto",
	scale = 1,
})

-- fallback for any other monitor you plug in
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- true if an external monitor is connected (disabled monitors aren't listed by hl.get_monitors)
local function external_connected()
	local n = #hl.get_monitors()
	if hl.get_monitor(internal) ~= nil then
		return n > 1
	end
	return n >= 1
end

local function lid_closed()
	local f = io.popen("cat /proc/acpi/button/lid/*/state 2>/dev/null")
	if not f then
		return false
	end
	local out = f:read("*a") or ""
	f:close()
	return out:find("closed") ~= nil
end

local function laptop_off()
	hl.monitor({ output = internal, disabled = true })
end

local function laptop_on()
	-- repeat mode and scale, otherwise the explicit rule falls back to scale 1
	hl.monitor({ output = internal, mode = "preferred", position = "auto", scale = 1.6, disabled = false })
end

hl.bind("switch:on:Lid Switch", function()
	if external_connected() then
		laptop_off()
	end
end, { locked = true })

hl.bind("switch:off:Lid Switch", laptop_on, { locked = true })

-- lid already closed when the monitor gets plugged in
hl.on("monitor.added", function()
	if lid_closed() and external_connected() then
		laptop_off()
	end
end)

-- a config reload re-enables a disabled laptop monitor, so re-apply the state
hl.on("config.reloaded", function()
	if lid_closed() and external_connected() then
		laptop_off()
	end
end)
