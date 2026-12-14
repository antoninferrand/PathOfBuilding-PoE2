-- Check the packaged version selectors and the old-build compatibility guard.
local frame, n, legacy = launch.OnFrame, 0
local function test(self)
	frame(self)
	assert(not self.promptMsg, self.promptMsg)
	local m = self.main
	local b = m.modes.BUILD
	n = n + 1
	if n == 5 then
		m:SetMode("BUILD", false, "Tree test")
	elseif n == 8 then
		local count = 0
		for _, asset in pairs(b.spec.tree.assets) do
			if asset[1]:find("_orbit_", 1, true) then
				assert(asset[1]:match("%.webp$") and asset.width > 0 and asset.height > 0, asset[1])
				count = count + 1
			end
		end
		assert(count > 0)
		b.treeTab.viewer.zoomLevel = 12
		b.treeTab.viewer.zoom = 1.2 ^ b.treeTab.viewer.zoomLevel
	elseif n == 10 then
		assert(#treeVersionList == 1 and treeVersionList[1] == latestTreeVersion)
		assert(b.spec.treeVersion == latestTreeVersion and b.spec.tree == m.tree[latestTreeVersion])
		assert(#b.treeTab.treeVersions == 1 and #b.compareTab.treeVersionDropdownList == 1)
		local xml = assert(b:SaveDB("Tree test"))
		legacy = xml:gsub('treeVersion="' .. latestTreeVersion .. '"', 'treeVersion="0_5"')
		assert(legacy ~= xml)
		m:SetMode("BUILD", false, "Tree test", xml)
	elseif n == 15 then
		assert(m.mode == "BUILD" and not m.popups[1])
		assert(b.spec.treeVersion == latestTreeVersion)
		assert(not b.compareTab:ImportBuild(legacy, "Legacy"))
		assert(m.popups[1].title == "Passive Tree Unavailable")
		m:ClosePopup()
		m:SetMode("BUILD", false, "Legacy", legacy)
	elseif n == 20 then
		assert(m.mode == "LIST" and m.popups[1].title == "Passive Tree Unavailable")
		assert(io.open(GetUserPath() .. "/passed", "w")):close()
		Exit()
	end
end

function launch:OnFrame()
	local ok, err = pcall(test, self)
	if not ok then
		print(err)
		os.exit(1)
	end
end
