--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Constantes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Constantes"))

local DEFAUTS = Constantes.DEFAUTS_CAMERA_MOBILE :: { [string]: any }

local VITESSE: number = Constantes.VITESSE_SUIVI_CAMERA_MOBILE

local joueur: Player = Players.LocalPlayer
local camera: Camera = workspace.CurrentCamera

local parametres: { [string]: any } = table.clone(DEFAUTS)
local pointSuivi: Vector3? = nil
local racineSuivie: BasePart? = nil
local hauteurSol: number = 0

local CameraMobile = {}

-- Remplace les paramètres de la caméra mobile.
-- attributs : table d'attributs ; seules les valeurs du même type que les défauts sont reprises.
-- Repart toujours des valeurs par défaut avant d'appliquer les attributs fournis.
function CameraMobile.configurer(attributs: { [string]: any }): ()
	parametres = table.clone(DEFAUTS)
	for nom: string, valeur: any in attributs do
		if typeof(valeur) == typeof(DEFAUTS[nom]) then
			parametres[nom] = valeur
		end
	end
end

-- Remet le suivi à zéro pour un recalage immédiat sur le personnage.
function CameraMobile.demarrer(): ()
	pointSuivi = nil
	racineSuivie = nil
end

-- Place la caméra en mode Scriptable derrière le personnage, en plongée.
-- dt : temps écoulé depuis la dernière image (utilisé pour le lissage du suivi).
-- Suit le HumanoidRootPart du personnage local ; première apparition = recalage immédiat.
function CameraMobile.mettreAJour(dt: number): ()
	local personnage: Model? = joueur.Character
	local racine: BasePart? = if personnage then personnage:FindFirstChild(Constantes.NOM_ROOTPART_PERSONNAGE) :: BasePart? else nil
	if racine == nil or not racine:IsA("BasePart") then
		return
	end

	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = parametres.ChampDeVision

	local angleEnRadians: number = math.rad(parametres.Angle)
	local decalage: Vector3 = Vector3.new(
		0,
		parametres.Distance * math.sin(angleEnRadians),
		parametres.Distance * math.cos(angleEnRadians)
	)

	local estNouveau: boolean = (racine ~= racineSuivie)
	if estNouveau then
		racineSuivie = racine
		hauteurSol = racine.Position.Y
	end

	local pointVoulu: Vector3 = Vector3.new(racine.Position.X, hauteurSol, racine.Position.Z)

	local point: Vector3
	if estNouveau or pointSuivi == nil then
		point = pointVoulu
	else
		local alpha: number = 1 - math.exp(-VITESSE * dt)
		point = pointSuivi:Lerp(pointVoulu, alpha)
	end
	pointSuivi = point

	camera.CFrame = CFrame.lookAt(point + decalage, point)
end

-- Type du module, déduit des signatures ci-dessus : CameraMobile.CameraMobile pour les autres scripts
export type CameraMobile = typeof(CameraMobile)

return CameraMobile
