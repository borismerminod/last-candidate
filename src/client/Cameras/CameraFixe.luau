--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Constantes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Constantes"))

local DEFAUTS = Constantes.DEFAUTS_CAMERA_FIXE :: { [string]: any }

local camera: Camera = workspace.CurrentCamera

local parametres: { [string]: any } = table.clone(DEFAUTS)
local repere: BasePart? = nil

local CameraFixe = {}

-- Remplace les paramètres de la caméra fixe.
-- attributs : table d'attributs ; seules les valeurs du même type que les défauts sont reprises.
-- Repart toujours des valeurs par défaut avant d'appliquer les attributs fournis.
function CameraFixe.configurer(attributs: { [string]: any }): ()
	parametres = table.clone(DEFAUTS)
	for nom: string, valeur: any in attributs do
		if typeof(valeur) == typeof(DEFAUTS[nom]) then
			parametres[nom] = valeur
		end
	end
end

-- Définit le repère dont la caméra recopie la position.
-- nouveauRepere : la Part placée dans la scène par la manche.
function CameraFixe.definirRepere(nouveauRepere: BasePart): ()
	repere = nouveauRepere
end

-- Rien à remettre à zéro : la position vient du repère.
function CameraFixe.demarrer(): ()
end

-- Recopie la position du repère dans la caméra principale.
-- N'agit pas si le repère est absent ou a été supprimé de la scène.
function CameraFixe.mettreAJour(_dt: number): ()
	if repere == nil or repere.Parent == nil then
		return
	end

	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = parametres.ChampDeVision
	camera.CFrame = repere.CFrame
end

-- Type du module, déduit des signatures ci-dessus : CameraFixe.CameraFixe pour les autres scripts
export type CameraFixe = typeof(CameraFixe)

return CameraFixe
