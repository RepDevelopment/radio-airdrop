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
