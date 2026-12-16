-- Caméra mobile : suit le personnage, vue en plongée (manche 1 ; plus tard manche 3).
-- Paramètres (attributs de ReglagesCamera dans la scène de la manche) :
--   Angle (degrés), Distance (studs), ChampDeVision (degrés).

local Players = game:GetService("Players")

-- Valeurs utilisées quand la manche ne fournit pas l'attribut
local DEFAUTS = {
	Angle = 60,
	Distance = 55,
	ChampDeVision = 50,
}

local VITESSE = 10 -- vitesse de rattrapage du personnage

local joueur = Players.LocalPlayer
local camera = workspace.CurrentCamera

local parametres = table.clone(DEFAUTS)
local pointSuivi = nil
local racineSuivie = nil
local hauteurSol = 0

local CameraMobile = {}

-- Remplace les paramètres : valeurs par défaut, puis attributs du bon type
function CameraMobile.configurer(attributs)
	parametres = table.clone(DEFAUTS)
	for nom, valeur in attributs do
		if typeof(valeur) == typeof(DEFAUTS[nom]) then
			parametres[nom] = valeur
		end
	end
end

function CameraMobile.demarrer()
	-- Oublier l'ancienne position : recalage immédiat sur le personnage
	pointSuivi = nil
	racineSuivie = nil
end

function CameraMobile.mettreAJour(dt)
	-- a. Trouver la HumanoidRootPart, sinon return
	local personnage = joueur.Character
	local racine = personnage and personnage:FindFirstChild("HumanoidRootPart")
	if not racine then
		return
	end

	-- b. CameraType = Scriptable, champ de vision et décalage selon les paramètres
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = parametres.ChampDeVision

	local angleEnRadians = math.rad(parametres.Angle)
	local decalage = Vector3.new(
		0,
		parametres.Distance * math.sin(angleEnRadians),
		parametres.Distance * math.cos(angleEnRadians)
	)

	-- c. Nouveau personnage ?
	local estNouveau = (racine ~= racineSuivie)
	if estNouveau then
		racineSuivie = racine
		hauteurSol = racine.Position.Y
	end

	local pointVoulu = Vector3.new(racine.Position.X, hauteurSol, racine.Position.Z)

	if estNouveau then
		-- oui → recalage immédiat
		pointSuivi = pointVoulu
	else
		-- non → rapprochement doux
		local alpha = 1 - math.exp(-VITESSE * dt)
		pointSuivi = pointSuivi:Lerp(pointVoulu, alpha)
	end

	-- d. Placer la caméra
	camera.CFrame = CFrame.lookAt(pointSuivi + decalage, pointSuivi)
end

return CameraMobile
