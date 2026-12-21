
--Récuperer les deux modules de Caméras
local CameraFixe = require(script.Parent.Cameras.CameraFixe)
local CameraMobile = require(script.Parent.Cameras.CameraMobile)
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

const PARAM_CONF = "Configuration"
const PARAM_MANCHE = "Manche"
const PARAM_CONF_CAMERA = "ReglagesCamera"
const PARAM_REPERE_CAMERA = "RepereCamera"
const PARAM_TYPE_CAMERA = "Type"
const PARAM_CAMERA_MOBILE = "Mobile"
local PARAM_CAMERA_FIXE = "Fixe"

local function chargerManche()
	
	local configuration = ReplicatedStorage:WaitForChild(PARAM_CONF)
	if not configuration then
		warn("Configuration est introuvable")
		return
	end
	
	local manche = configuration:GetAttribute(PARAM_MANCHE)
	if not manche then
		warn("Aucune manche n'est configurée")
		return
	end
	local map = workspace:WaitForChild(manche)
	if not map then
		warn(`{manche} est introuvable dans Workspace`)
		return
	end
	
	local reglagesCamera =map:FindFirstChild(PARAM_CONF_CAMERA)
	if not reglagesCamera then
		warn(`{manche}.ReglagesCamera est introuvable`)
		return
	end
	
	local typeCamera = reglagesCamera:GetAttribute(PARAM_TYPE_CAMERA)
	if typeCamera == PARAM_CAMERA_FIXE then
		local repereCamera = map:WaitForChild(PARAM_REPERE_CAMERA)
		if not(repereCamera == nil) then
			CameraFixe.definirRepere(repereCamera)
			CameraFixe.configurer(reglagesCamera:GetAttributes())
			CameraFixe.demarrer()
			RunService:UnbindFromRenderStep("CameraManche")
			RunService:BindToRenderStep("CameraManche", Enum.RenderPriority.Camera.Value + 1, CameraFixe.mettreAJour)
		else
			warn(`{manche}.RepereCamera est introuvable`)
		end
	elseif typeCamera == PARAM_CAMERA_MOBILE then
		CameraMobile.configurer(reglagesCamera:GetAttributes())
		CameraMobile.demarrer()
		RunService:UnbindFromRenderStep("CameraManche")
		RunService:BindToRenderStep("CameraManche", Enum.RenderPriority.Camera.Value + 1, CameraMobile.mettreAJour)
	else
		warn("Type de caméra invalide")
	end
	
end

chargerManche()