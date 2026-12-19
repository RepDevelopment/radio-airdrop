# radio airdrop

<img src="media/clip.webp" width="100%">

a plane drops a crate every 15-20 min with parachute, u can also call it with a radio: find the pilot frequency, ask for it and it falls near u.

[full video](https://youtu.be/W2aSq_iGIy4)

the hard part is the spot. the server raycasts down skipping invisible parts, checks the floor is flat around, its not water, and its not on top of something compared to the ring around, so the crate dont land on a roof or in a lake.

### asking by radio

the client only sends the frequency. the server checks who u are, that u are next to your own radio, the cooldown (saved in your data) and that two calls cant overlap.

```lua
local function call(freq: number, player: Player?)
	if not player or calling[player] or typeof(freq) ~= "number" or not RadioStations.onAirdrop(freq) or not Validar.ritmo(player, "RadioCall", 1) then
		return
	end
	local piece = open[player]
	if player ~= BuildService.owner() or not piece or not near(player, piece) then
		return
	end
	if not ServicioDatos.tienePerfil(player) then
		RedAirdrop.packets.Answer.sendTo(NO_SIGNAL, player)
		return
	end
	local now = os.time()
	local last = if STUDIO then studioAt[player] else ServicioDatos.leer(player, PATH)
	if typeof(last) == "number" and now - last < AirdropConfig.RADIO_COOLDOWN then
		RedAirdrop.packets.Answer.sendTo(BUSY, player)
		return
	end
	calling[player] = true
	local ok = AirdropService.spawn(AirdropConfig.RADIO, Pieces.box(piece).Position)
	calling[player] = nil
	if ok and STUDIO then
		studioAt[player] = now
	elseif ok then
		ServicioDatos.escribir(player, PATH, now)
	end
	RedAirdrop.packets.Answer.sendTo(if ok then OK else NO_SIGNAL, player)
end
```

### one timeline for everyone

the server decides the times once with its clock, so everyone sees the plane and the crate in the same place, even if they join late.

```lua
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
```

the full source is private, here are only some parts so u can see how i write it. all rights reserved.
