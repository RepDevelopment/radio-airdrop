local function solid(hit: RaycastResult?): boolean
	return hit ~= nil and hit.Material ~= Enum.Material.Water and hit.Normal.Y > 0.85
end

local function check(x: number, z: number, p: RaycastParams): Vector3?
	local center = floor(x, z, p)
	if not (center and solid(center)) then
		return nil
	end
	local y = center.Position.Y
	local heights = {}
	for i = 1, RING do
		local a = i / RING * math.pi * 2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local near = floor(x + dir.X * Config.SPOT_CLEAR, z + dir.Z * Config.SPOT_CLEAR, p)
		if not (near and solid(near)) or math.abs(near.Position.Y - y) > Config.SPOT_FLAT then
			return nil
		end
		local far = floor(x + dir.X * Config.SPOT_RING, z + dir.Z * Config.SPOT_RING, p)
		if not far then
			return nil
		end
		table.insert(heights, far.Position.Y)
	end
	table.sort(heights)
	local median = (heights[RING // 2] + heights[RING // 2 + 1]) / 2
	if y > median + Config.SPOT_RISE then
		return nil
	end
	return center.Position
end
