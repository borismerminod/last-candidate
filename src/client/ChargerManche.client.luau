local CameraFixe = require(script.Parent.Cameras.CameraFixe)
local CameraMobile = require(script.Parent.Cameras.CameraMobile)
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConfigManche = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ConfigManche"))

local PARAM_CONF_CAMERA = "ReglagesCamera"
local PARAM_REPERE_CAMERA = "RepereCamera"
local PARAM_TYPE_CAMERA = "Type"
local PARAM_CAMERA_MOBILE = "Mobile"
local PARAM_CAMERA_FIXE = "Fixe"

-- Applique le type de caméra demandé par les réglages de la manche.
-- reglages : table d'attributs issue de GetAttributes() ; instanceReglages : instance ReglagesCamera (Parent = la Manche).
-- Type "Fixe" : attend le RepereCamera de la Manche, configure CameraFixe puis le lie au RenderStep.
-- Type "Mobile" : configure CameraMobile puis le lie au RenderStep.
-- Type inconnu : avertissement affiché, aucune caméra modifiée.
local function deriverCamera(reglages, instanceReglages)
	local typeCamera = reglages[PARAM_TYPE_CAMERA]
	if typeCamera == PARAM_CAMERA_FIXE then
		local repereCamera = instanceReglages.Parent:WaitForChild(PARAM_REPERE_CAMERA)
		if not (repereCamera == nil) then
			CameraFixe.definirRepere(repereCamera)
			CameraFixe.configurer(reglages)
			CameraFixe.demarrer()
			RunService:UnbindFromRenderStep("CameraManche")
			RunService:BindToRenderStep("CameraManche", Enum.RenderPriority.Camera.Value + 1, CameraFixe.mettreAJour)
		else
			warn(`{instanceReglages.Parent}.RepereCamera est introuvable`)
		end
	elseif typeCamera == PARAM_CAMERA_MOBILE then
		CameraMobile.configurer(reglages)
		CameraMobile.demarrer()
		RunService:UnbindFromRenderStep("CameraManche")
		RunService:BindToRenderStep("CameraManche", Enum.RenderPriority.Camera.Value + 1, CameraMobile.mettreAJour)
	else
		warn("Type de caméra invalide")
	end
end

-- Charge la configuration de caméra via ConfigManche et applique le type de caméra.
-- Affiche le message d'erreur et s'arrête si la configuration est introuvable.
local function chargerCamera()
	local reglages, message = ConfigManche.chargerConfiguration(PARAM_CONF_CAMERA)
	if reglages == nil then
		warn(message)
		return
	end
	deriverCamera(reglages, message)
end

chargerCamera()
