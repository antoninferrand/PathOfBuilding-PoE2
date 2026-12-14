-- Only touch fixtures in the disposable profile provided by run.py.
local init = launch.OnInit
local function test(self)
	init(self)
	local root = assert(os.getenv("POB_TEST_HOME")) .. "/"
	local src, dst = root .. "source/", root .. "destination/"
	local nested = "Builds/subfolder/"
	local function read(path)
		local file = assert(io.open(path, "r"))
		local text = file:read("*a")
		file:close()
		return text
	end
	for _, path in ipairs({ src, dst }) do
		assert(MakeDir(path .. nested))
		local file = assert(io.open(path .. nested .. "build.xml", "w"))
		assert(file:write(path))
		assert(file:close())
	end

	local ok, err = RemoveDir(src .. "Builds")
	assert(not ok and err)
	ok, err = RemoveDir(src .. nested, false)
	assert(not ok and err)
	assert(read(src .. nested .. "build.xml") == src)

	-- A collision must preserve every file on both sides.
	ok, err = self.main:MoveFolder("Builds", src, dst)
	assert(not ok and err)
	assert(self.main.popups[1].title == "Error")
	self.main:ClosePopup()
	assert(read(src .. nested .. "build.xml") == src)
	assert(read(dst .. nested .. "build.xml") == dst)

	assert(RemoveDir(dst .. "Builds", true))
	assert(self.main:MoveFolder("Builds", src, dst))
	assert(read(dst .. nested .. "build.xml") == src)
	assert(RemoveDir(src))
	ok, err = RemoveDir(src)
	assert(not ok and err)
	assert(RemoveDir(dst, true))
	assert(io.open(root .. "passed", "w")):close()
	Exit()
end

function launch:OnInit()
	local ok, err = pcall(test, self)
	if not ok then
		print(err)
		os.exit(1)
	end
end
