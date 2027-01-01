--!strict

local Players: Players = game:GetService("Players")
local ReplicatedStorage: ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService: RunService = game:GetService("RunService")

local CameraFixe = require(script.Parent.Modules.Cameras.CameraFixe)
local CameraMobile = require(script.Parent.Modules.Cameras.CameraMobile)
local ConfigManche = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ConfigManche"))
local Constantes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Constantes"))
local Dash = require(script.Parent.Modules.Dash)
local GestionGUI = require(script.Parent.Modules.GestionGUI)

-- Types des modules caméra (exportés par chaque module avec typeof)
type CameraFixe = CameraFixe.CameraFixe
type CameraMobile = CameraMobile.CameraMobile

local joueur: Player = Players.LocalPlayer :: Player

local avertissementAffiche: boolean = false
local racineSuivie: BasePart? = nil
local verrouX: number? = nil
local verrouZ: number? = nil


local function surArriveeJoueur(): ()
	local nomManche: string? = ConfigManche.getConfiguration():GetAttribute(Constantes.ATTRIBUT_MANCHE) :: string?
	if not nomManche then
		warn("[GestionnaireJeu] Aucune manche n'est configurée")
		return
	end

	GestionGUI.activerManche(joueur, nomManche)
end

local function deriverCamera(reglages: { [string]: any }, instanceReglages: Instance): ()
	local typeCamera: string? = reglages[Constantes.ATTRIBUT_TYPE_CAMERA]

	-- L'une ou l'autre caméra : les deux modules ont configurer, demarrer et mettreAJour
	local cameraChoisie: CameraFixe | CameraMobile
	if typeCamera == Constantes.TYPE_CAMERA_FIXE then
		local repereCamera: Instance = instanceReglages.Parent :: Instance
		local objetRepere: Instance = repereCamera:WaitForChild(Constantes.ATTRIBUT_REPERE_CAMERA)
		if objetRepere == nil or not objetRepere:IsA("BasePart") then
			warn(`{instanceReglages.Parent}.RepereCamera est introuvable`)
			return
		end
		CameraFixe.definirRepere(objetRepere)
		cameraChoisie = CameraFixe
	elseif typeCamera == Constantes.TYPE_CAMERA_MOBILE then
		cameraChoisie = CameraMobile
	else
		warn("Type de caméra invalide")
		return
	end

	cameraChoisie.configurer(reglages)
	cameraChoisie.demarrer()
	RunService:UnbindFromRenderStep(Constantes.NOM_RENDERSTEP_CAMERA)
	RunService:BindToRenderStep(Constantes.NOM_RENDERSTEP_CAMERA, Enum.RenderPriority.Camera.Value + 1, cameraChoisie.mettreAJour)
end

local function chargerCamera(): ()
	-- chargerConfiguration renvoie (attributs, instance) ou (nil, message d'erreur)
	local reglages: { [string]: any }?, instanceOuErreur: any = ConfigManche.chargerConfiguration(Constantes.NOM_REGLAGES_CAMERA)
	if reglages == nil then
		warn(instanceOuErreur)
		return
	end
	deriverCamera(reglages, instanceOuErreur)
end

local function trouverReglages(): Instance?
	local map: Instance? = ConfigManche.getManche()
	return if map then map:FindFirstChild(Constantes.NOM_REGLAGES_PERSONNAGE) else nil
end

local function estAutorise(reglages: Instance, attribut: string): boolean
	local valeur: any = reglages:GetAttribute(attribut)
	if valeur == nil then
		return true
	end
	return valeur == true or valeur == 1
end

local function bloquerDeplacement(): ()
	local personnage: Model? = joueur.Character
	local racine: BasePart? = if personnage then personnage:FindFirstChild(Constantes.NOM_ROOTPART_PERSONNAGE) :: BasePart? else nil
	if racine == nil then
		return
	end

	if racine ~= racineSuivie then
		racineSuivie = racine
		verrouX = nil
		verrouZ = nil
	end

	local reglages: Instance? = trouverReglages()
	if reglages == nil then
		if not avertissementAffiche then
			warn("[GestionnaireJeu] ReglagesPersonnage introuvable pour la manche en cours : déplacements libres")
			avertissementAffiche = true
		end
		verrouX = nil
		verrouZ = nil
		return
	end
	avertissementAffiche = false

	local gaucheDroite: boolean = estAutorise(reglages, Constantes.ATTRIBUT_DIRECTION_GAUCHE_DROITE)
	local avantArriere: boolean = estAutorise(reglages, Constantes.ATTRIBUT_DIRECTION_AVANT_ARRIERE)

	if gaucheDroite then
		verrouX = nil
	elseif verrouX == nil then
		verrouX = racine.Position.X
	end

	if avantArriere then
		verrouZ = nil
	elseif verrouZ == nil then
		verrouZ = racine.Position.Z
	end

	if verrouX == nil and verrouZ == nil then
		return
	end

	local vitesse: Vector3 = racine.AssemblyLinearVelocity
	racine.AssemblyLinearVelocity = Vector3.new(
		if verrouX then 0 else vitesse.X,
		vitesse.Y,
		if verrouZ then 0 else vitesse.Z
	)

	local position: Vector3 = racine.Position
	local ecartX: number = if verrouX then verrouX - position.X else 0
	local ecartZ: number = if verrouZ then verrouZ - position.Z else 0
	if ecartX ~= 0 or ecartZ ~= 0 then
		racine.CFrame = racine.CFrame + Vector3.new(ecartX, 0, ecartZ)
	end
end

local function activerDash(): ()
	local attributs: {[string]: any}? = ConfigManche.chargerConfiguration(Constantes.NOM_REGLAGES_PERSONNAGE)
	if attributs == nil then
		return
	end

	local utiliserDash: any = attributs[Constantes.ATTRIBUT_UTILISER_DASH]
	if utiliserDash == true then
		Dash.demarrer(joueur)
	end
end 

local function main(): ()
	chargerCamera()
	surArriveeJoueur()
	activerDash()
	RunService.PostSimulation:Connect(bloquerDeplacement)
end

main()