--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Constantes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Constantes"))

local ConfigManche: { [string]: any } = {}

ConfigManche.manche = nil
ConfigManche.configuration = nil

-- Retourne le conteneur de configuration depuis ReplicatedStorage.
-- Le met en cache dans ConfigManche.configuration à la première récupération.
function ConfigManche.getConfiguration(): Instance
	if ConfigManche.configuration == nil then
		ConfigManche.configuration = ReplicatedStorage:WaitForChild(Constantes.NOM_CONFIGURATION)
	end
	return ConfigManche.configuration
end

-- Lit l'attribut Manche de la configuration pour connaître son nom.
-- Ne récupère l'objet dans le Workspace que si ConfigManche.manche est nil, sinon retourne la manche en cache.
-- Retourne (manche, nil) ou (nil, message d'erreur) si aucune manche n'est configurée.
function ConfigManche.getManche(): (Instance?, string?)
	local nomManche: string? = ConfigManche.getConfiguration():GetAttribute(Constantes.ATTRIBUT_MANCHE) :: string?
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
function ConfigManche.getReglages(manche: Instance, nomConfig: string): (Instance?, {[string]: any}?, string?)
	local instance: Instance? = manche:FindFirstChild(nomConfig)
	if not instance then
		return nil, nil, string.format("%s.%s est introuvable", tostring(manche), nomConfig)
	end

	return instance, instance:GetAttributes(), nil
end

-- Point d'entrée complet : récupère la manche courante puis ses réglages nomConfig.
-- Remplit les attributs ConfigManche.manche et ConfigManche.configuration au passage.
-- Retourne (attributs, instance) ou (nil, message d'erreur) ; avertit via warn en cas d'échec.
function ConfigManche.chargerConfiguration(nomConfig: string): ({[string]: any}?, any)
	local manche: Instance?, erreur: string? = ConfigManche.getManche()
	if not manche then
		warn(`[ConfigManche] {erreur}`)
		return nil, erreur
	end

	local instance: Instance?, attributs: {[string]: any}?, erreur2: string? = ConfigManche.getReglages(manche, nomConfig)
	if not instance then
		warn(`[ConfigManche] {erreur2}`)
		return nil, erreur2
	end

	return attributs, instance
end

return ConfigManche