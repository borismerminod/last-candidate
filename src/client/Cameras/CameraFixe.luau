local DEFAUTS = {
	ChampDeVision = 50,
}

local camera = workspace.CurrentCamera

local parametres = table.clone(DEFAUTS)
local repere = nil

local CameraFixe = {}

-- Remplace les paramètres de la caméra fixe.
-- attributs : table d'attributs ; seules les valeurs du même type que les défauts sont reprises.
-- Repart toujours des valeurs par défaut avant d'appliquer les attributs fournis.
function CameraFixe.configurer(attributs)
	parametres = table.clone(DEFAUTS)
	for nom, valeur in attributs do
		if typeof(valeur) == typeof(DEFAUTS[nom]) then
			parametres[nom] = valeur
		end
	end
end

-- Définit le repère dont la caméra recopie la position.
-- nouveauRepere : la Part placée dans la scène par la manche.
function CameraFixe.definirRepere(nouveauRepere)
	repere = nouveauRepere
end

-- Rien à remettre à zéro : la position vient du repère.
function CameraFixe.demarrer()
end

-- Recopie la position du repère dans la caméra principale.
-- N'agit pas si le repère est absent ou a été supprimé de la scène.
function CameraFixe.mettreAJour(_dt)
	if repere == nil or repere.Parent == nil then
		return
	end

	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = parametres.ChampDeVision
	camera.CFrame = repere.CFrame
end

return CameraFixe
