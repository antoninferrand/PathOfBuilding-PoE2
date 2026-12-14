-- Exercise SDL's actual quit event and the application's save dialog.
local ffi = require("ffi")
ffi.cdef[[bool SDL_PushEvent(void *event);]]
local sdl = ffi.load(GetScriptPath() .. "/../../Frameworks/libSDL3.0.dylib")
local function quit()
	local event = ffi.new("uint64_t[16]", 0x100) -- SDL_EVENT_QUIT
	assert(sdl.SDL_PushEvent(event))
end

local case = os.getenv("POB_TEST_CASE")
local frame, onExit = launch.OnFrame, launch.OnExit
local n, ready = 0, false
function launch:OnFrame()
	frame(self)
	local m = self.main
	local b = m.modes.BUILD
	n = n + 1
	if n == 5 then
		m:SetMode("BUILD", false, "Quit test")
	elseif n == 10 then
		assert(m.mode == "BUILD")
		if case == "clean" then
			assert(not b.unsaved)
			ready = true
			quit()
		else
			b.dbFileName = m.buildPath .. "Quit test.xml"
			b.characterLevelAutoMode = false
			b.characterLevel = 42
			b.modFlag = true
		end
	elseif n == 12 then
		assert(b.unsaved)
		quit()
	elseif n == 13 then
		quit() -- A repeated quit must not stack another dialog.
	elseif n == 14 then
		assert(m.popups[1].title == "Save Changes")
		m.popups[1].controls.close:Click()
		assert(b.unsaved and not m.popups[1])
		quit()
	elseif n == 16 then
		assert(m.popups[1].title == "Save Changes")
		ready = true
		m.popups[1].controls[case]:Click()
	elseif n > 18 then
		os.exit(1)
	end
end

function launch:OnExit()
	onExit(self)
	if ready then
		assert(io.open(GetUserPath() .. "/passed", "w")):close()
	end
end
