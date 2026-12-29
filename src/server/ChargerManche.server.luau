local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ConfigManche = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ConfigManche"))

const PARAM_MANCHE = "Manche"
const PARAM_CONF = "Configuration"

-- Charge la manche choisie dans ReplicatedStorage > Configuration (attribut "Manche").
-- Sort la map correspondante de ServerStorage et la place dans Workspace.
-- Affiche un avertissement et s'arrête si la configuration, l'attribut ou la map est introuvable.
local function chargerManche()
	local configuration = ConfigManche.getConfiguration()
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
