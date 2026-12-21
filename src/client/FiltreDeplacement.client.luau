-- Autorise ou bloque les déplacements du joueur selon les réglages de la manche en cours :
-- attributs de Workspace > <Manche> > ReglagesPersonnage
--   DirectionGaucheDroite : gauche / droite de l'écran (axe X du monde)
--   DirectionAvantArriere : haut / bas de l'écran (axe Z du monde)
-- Valeur acceptée : case à cocher (true / false) ou nombre (1 / 0).
-- Attribut ou réglages absents = déplacement autorisé.
--
-- Blocage physique : à chaque image, juste après la physique, le personnage est
-- remis sur sa position de référence pour chaque axe bloqué, et sa vitesse sur cet
-- axe est annulée. Ne dépend pas des contrôles de Roblox (clavier, manette, mobile).
-- Défaut connu : en appuyant dans une direction bloquée, le personnage se tourne
-- et marche sur place.
-- Suppose une caméra qui regarde vers -Z (toutes les caméras du jeu) : gauche / droite
-- de l'écran = axe X du monde, haut / bas = axe Z.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

const ATTRIBUT_GAUCHE_DROITE = "DirectionGaucheDroite"
const ATTRIBUT_AVANT_ARRIERE = "DirectionAvantArriere"

local joueur = Players.LocalPlayer

local avertissementAffiche = false

-- Positions de référence des axes bloqués (nil = axe libre)
local racineSuivie = nil
local verrouX = nil
local verrouZ = nil

-- Réglages du personnage pour la manche en cours (nil si introuvables)
local function trouverReglages()
	local configuration = ReplicatedStorage:FindFirstChild("Configuration")
	local manche = configuration and configuration:GetAttribute("Manche")
	local map = manche and workspace:FindFirstChild(manche)
	return map and map:FindFirstChild("ReglagesPersonnage")
end

local function estAutorise(reglages, attribut)
	local valeur = reglages:GetAttribute(attribut)
	if valeur == nil then
		return true
	end
	return valeur == true or valeur == 1
end

local function bloquerDeplacement()
	local personnage = joueur.Character
	local racine = personnage and personnage:FindFirstChild("HumanoidRootPart")
	if racine == nil then
		return
	end

	-- Nouveau personnage (apparition, Reset) : oublier les anciennes références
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

	-- Relever la position de référence au moment où un axe devient bloqué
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

	-- Tout est autorisé : on ne touche à rien
	if verrouX == nil and verrouZ == nil then
		return
	end

	-- 1. Annuler la vitesse sur les axes bloqués
	local vitesse = racine.AssemblyLinearVelocity
	racine.AssemblyLinearVelocity = Vector3.new(
		if verrouX then 0 else vitesse.X,
		vitesse.Y,
		if verrouZ then 0 else vitesse.Z
	)

	-- 2. Replacer le personnage sur sa position de référence (tout le corps suit la racine)
	local position = racine.Position
	local ecartX = if verrouX then verrouX - position.X else 0
	local ecartZ = if verrouZ then verrouZ - position.Z else 0
	if ecartX ~= 0 or ecartZ ~= 0 then
		racine.CFrame = racine.CFrame + Vector3.new(ecartX, 0, ecartZ)
	end
end

-- Juste après la physique : on corrige le résultat, quoi qu'aient fait les contrôles
RunService.PostSimulation:Connect(bloquerDeplacement)
