-- Caméra fixe : recopie la position d'un repère placé dans la scène (manche 2 ; plus tard manche 4).
-- Paramètre (attribut de ReglagesCamera dans la scène de la manche) :
--   ChampDeVision (degrés).
-- Position : une Part invisible et ancrée, fournie par la manche (definirRepere).

-- Valeurs utilisées quand la manche ne fournit pas l'attribut
local DEFAUTS = {
	ChampDeVision = 50,
}

local camera = workspace.CurrentCamera

local parametres = table.clone(DEFAUTS)
local repere = nil

local CameraFixe = {}

-- Remplace les paramètres : valeurs par défaut, puis attributs du bon type
function CameraFixe.configurer(attributs)
	parametres = table.clone(DEFAUTS)
	for nom, valeur in attributs do
		if typeof(valeur) == typeof(DEFAUTS[nom]) then
			parametres[nom] = valeur
		end
	end
end

function CameraFixe.definirRepere(nouveauRepere)
	repere = nouveauRepere
end

function CameraFixe.demarrer()
	-- Rien à remettre à zéro : la position vient du repère
end

function CameraFixe.mettreAJour(_dt)
	-- Repère pas encore chargé, ou supprimé : on attend
	if repere == nil or repere.Parent == nil then
		return
	end

	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = parametres.ChampDeVision
	camera.CFrame = repere.CFrame
end

return CameraFixe
