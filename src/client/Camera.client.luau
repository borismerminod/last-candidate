local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ANGLE = 60
local DISTANCE = 55
local CHAMP_DE_VISION = 50
local VITESSE = 10

local angleEnRadians = math.rad(ANGLE)
local DECALAGE = Vector3.new(0, DISTANCE * math.sin(angleEnRadians), DISTANCE * math.cos(angleEnRadians))

local joueur = Players.LocalPlayer
local camera = workspace.CurrentCamera

local pointSuivi = nil   
local racineSuivie = nil  
local hauteurSol = 0    

local function mettreAJourCamera(dt)
	-- a. Trouver la HumanoidRootPart, sinon return
	local personnage = joueur.Character
	local racine = personnage and personnage:FindFirstChild("HumanoidRootPart")
	if not racine then
		return
	end

	-- b. CameraType = Scriptable, FieldOfView = CHAMP_DE_VISION
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = CHAMP_DE_VISION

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
	camera.CFrame = CFrame.lookAt(pointSuivi + DECALAGE, pointSuivi)
end

RunService:BindToRenderStep("CameraAerienne", Enum.RenderPriority.Camera.Value + 1, mettreAJourCamera)
