function AirdropService.spawn(kind: number, near: Vector3?): boolean
	local spot = if near then DropSpot.near(near) else DropSpot.random()
	if not spot then
		return false
	end
	lastId = lastId % 65535 + 1
	local t = now() + (if near then AirdropConfig.RADIO_DELAY else 0)
	local dropAt = t + AirdropConfig.FLARE_LEAD
	local d: Drop = {
		id = lastId,
		kind = kind,
		land = spot,
		yaw = rng:NextNumber(0, math.pi * 2),
		start = t,
		dropAt = dropAt,
		landAt = dropAt + AirdropConfig.fallTime(),
		opened = false,
	}
	drops[d.id] = d
	RedAirdrop.packets.Drop.sendToAll(packet(d))
	task.delay(d.landAt - now(), land, d)
	task.delay(d.landAt + AirdropConfig.LIFE - now(), remove, d)
	return true
end
