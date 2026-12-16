-- Charge la manche choisie dans ReplicatedStorage > Configuration (attribut "Manche") :
-- sa map est sortie de ServerStorage et placée dans Workspace.
-- Le client lit le même attribut pour régler sa caméra.

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

const PARAM_MANCHE = "Manche"
const PARAM_CONF = "Configuration"

local function chargerManche()
	-- Côté serveur, tout existe dès le démarrage : pas besoin d'attendre
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	if shared == nil then
		warn("Shared non récupérable")
		return
	end
	
	local configuration = shared:FindFirstChild(PARAM_CONF)
	if configuration == nil then
		warn("Confiruation non trouvée")
		return
	end


	local manche = configuration:GetAttribute(PARAM_MANCHE)
	if manche == nil then
		warn(`[ChargerManche] Attribut {PARAM_MANCHE} introuvable sur {PARAM_CONF}`)
		return
	end

	local map = ServerStorage:FindFirstChild(manche)
	if map == nil then
		warn(`[ChargerManche] {manche} introuvable dans ServerStorage`)
		return
	end

	map.Parent = workspace
end

chargerManche()
