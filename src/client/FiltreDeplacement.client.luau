local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ConfigManche = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ConfigManche"))

const ATTRIBUT_GAUCHE_DROITE = "DirectionGaucheDroite"
const ATTRIBUT_AVANT_ARRIERE = "DirectionAvantArriere"

local joueur = Players.LocalPlayer

local avertissementAffiche = false

local racineSuivie = nil
local verrouX = nil
local verrouZ = nil

-- Cherche le dossier ReglagesPersonnage de la manche en cours dans Workspace.
-- Retourne nil si la manche ou le dossier de réglages est introuvable.
local function trouverReglages()
	local map = ConfigManche.getManche()
	return map and map:FindFirstChild("ReglagesPersonnage")
end

-- Indique si un axe de déplacement est autorisé pour la manche en cours.
-- reglages : instance ReglagesPersonnage ; attribut : nom de l'attribut à lire.
-- Attribut absent : autorisé (réglage par défaut). Valeur acceptée : true ou 1.
local function estAutorise(reglages, attribut)
	local valeur = reglages:GetAttribute(attribut)
	if valeur == nil then
		return true
	end
	return valeur == true or valeur == 1
end

-- Bloque physiquement le personnage local sur les axes interdits par la manche.
-- Appelée à chaque image juste après la physique (PostSimulation), quels que soient les contrôles.
-- Annule la vitesse et replace le personnage sur sa position de référence pour chaque axe bloqué.
-- Oublie les références quand le personnage change (apparition, Reset).
-- Sans ReglagesPersonnage : déplacements libres, avertissement affiché une seule fois.
local function bloquerDeplacement()
	local personnage = joueur.Character
	local racine = personnage and personnage:FindFirstChild("HumanoidRootPart")
	if racine == nil then
		return
	end

	if racine ~= racineSuivie then
		racineSuivie = racine
		verrouX = nil
		verrouZ = nil
	end

	local reglages = trouverReglages()
	if reglages == nil then
		if not avertissementAffiche then
			warn("[FiltreDeplacement] ReglagesPersonnage introuvable pour la manche en cours : déplacements libres")
			avertissementAffiche = true
		end
		verrouX = nil
		verrouZ = nil
		return
	end
	avertissementAffiche = false

	local gaucheDroite = estAutorise(reglages, ATTRIBUT_GAUCHE_DROITE)
	local avantArriere = estAutorise(reglages, ATTRIBUT_AVANT_ARRIERE)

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

	local vitesse = racine.AssemblyLinearVelocity
	racine.AssemblyLinearVelocity = Vector3.new(
		if verrouX then 0 else vitesse.X,
		vitesse.Y,
		if verrouZ then 0 else vitesse.Z
	)

	local position = racine.Position
	local ecartX = if verrouX then verrouX - position.X else 0
	local ecartZ = if verrouZ then verrouZ - position.Z else 0
	if ecartX ~= 0 or ecartZ ~= 0 then
		racine.CFrame = racine.CFrame + Vector3.new(ecartX, 0, ecartZ)
	end
end

RunService.PostSimulation:Connect(bloquerDeplacement)
