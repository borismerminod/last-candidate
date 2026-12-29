local Players = game:GetService("Players")

local DEFAUTS = {
	Angle = 60,
	Distance = 55,
	ChampDeVision = 50,
}

local VITESSE = 10

local joueur = Players.LocalPlayer
local camera = workspace.CurrentCamera

local parametres = table.clone(DEFAUTS)
local pointSuivi = nil
local racineSuivie = nil
local hauteurSol = 0

local CameraMobile = {}

-- Remplace les paramètres de la caméra mobile.
-- attributs : table d'attributs ; seules les valeurs du même type que les défauts sont reprises.
-- Repart toujours des valeurs par défaut avant d'appliquer les attributs fournis.
function CameraMobile.configurer(attributs)
	parametres = table.clone(DEFAUTS)
	for nom, valeur in attributs do
		if typeof(valeur) == typeof(DEFAUTS[nom]) then
			parametres[nom] = valeur
		end
	end
end

-- Remet le suivi à zéro pour un recalage immédiat sur le personnage.
function CameraMobile.demarrer()
	pointSuivi = nil
	racineSuivie = nil
end

-- Place la caméra en mode Scriptable derrière le personnage, en plongée.
-- dt : temps écoulé depuis la dernière image (utilisé pour le lissage du suivi).
-- Suit le HumanoidRootPart du personnage local ; première apparition = recalage immédiat.
function CameraMobile.mettreAJour(dt)
	local personnage = joueur.Character
	local racine = personnage and personnage:FindFirstChild("HumanoidRootPart")
	if not racine then
		return
	end

	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = parametres.ChampDeVision

	local angleEnRadians = math.rad(parametres.Angle)
	local decalage = Vector3.new(
		0,
		parametres.Distance * math.sin(angleEnRadians),
		parametres.Distance * math.cos(angleEnRadians)
	)

	local estNouveau = (racine ~= racineSuivie)
	if estNouveau then
		racineSuivie = racine
		hauteurSol = racine.Position.Y
	end

	local pointVoulu = Vector3.new(racine.Position.X, hauteurSol, racine.Position.Z)

	if estNouveau then
		pointSuivi = pointVoulu
	else
		local alpha = 1 - math.exp(-VITESSE * dt)
		pointSuivi = pointSuivi:Lerp(pointVoulu, alpha)
	end

	camera.CFrame = CFrame.lookAt(pointSuivi + decalage, pointSuivi)
end

return CameraMobile
