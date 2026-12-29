local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Constantes liées à l'emplacement et au nom du conteneur de configuration.
local PARAM_CONF = "Configuration"
local PARAM_MANCHE = "Manche"

local ConfigManche = {}

ConfigManche.manche = nil
ConfigManche.configuration = nil

-- Retourne le conteneur de configuration depuis ReplicatedStorage.
-- Le met en cache dans ConfigManche.configuration à la première récupération.
function ConfigManche.getConfiguration()
	if ConfigManche.configuration == nil then
		ConfigManche.configuration = ReplicatedStorage:WaitForChild(PARAM_CONF)
	end
	return ConfigManche.configuration
end

-- Lit l'attribut Manche de la configuration pour connaître son nom.
-- Ne récupère l'objet dans le Workspace que si ConfigManche.manche est nil, sinon retourne la manche en cache.
-- Retourne (manche, nil) ou (nil, message d'erreur) si aucune manche n'est configurée.
function ConfigManche.getManche()
	local nomManche = ConfigManche.getConfiguration():GetAttribute(PARAM_MANCHE)
	if not nomManche then
		return nil, "Aucune manche n'est configurée"
	end

	if not ConfigManche.manche then
		ConfigManche.manche = workspace:WaitForChild(nomManche)
	end

	return ConfigManche.manche, nil
end

-- Recherche l'enfant nomConfig dans la manche donnée.
-- Retourne (instance, ses attributs, nil) ou (nil, nil, message d'erreur) si l'enfant est introuvable.
function ConfigManche.getReglages(manche, nomConfig)
	local instance = manche:FindFirstChild(nomConfig)
	if not instance then
		return nil, nil, string.format("%s.%s est introuvable", tostring(manche), nomConfig)
	end

	return instance, instance:GetAttributes(), nil
end

-- Point d'entrée complet : récupère la manche courante puis ses réglages nomConfig.
-- Remplit les attributs ConfigManche.manche et ConfigManche.configuration au passage.
-- Retourne (attributs, instance) ou (nil, message d'erreur) ; avertit via warn en cas d'échec.
function ConfigManche.chargerConfiguration(nomConfig)
	local manche, erreur = ConfigManche.getManche()
	if not manche then
		warn(`[ConfigManche] {erreur}`)
		return nil, erreur
	end

	local instance, attributs, erreur2 = ConfigManche.getReglages(manche, nomConfig)
	if not instance then
		warn(`[ConfigManche] {erreur2}`)
		return nil, erreur2
	end

	return attributs, instance
end

return ConfigManche