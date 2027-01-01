--!strict

local Players: Players = game:GetService("Players")
local ReplicatedStorage: ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage: ServerStorage = game:GetService("ServerStorage")

local ConfigManche = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ConfigManche"))
local Constantes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Constantes"))
local ReglagesPersonnage = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ReglagesPersonnage"))


local function chargerManche(): ()
	local configuration: Instance? = ConfigManche.getConfiguration()
	if configuration == nil then
		warn("[GestionnaireJeu] Configuration non trouvée")
		return
	end

	local manche: string? = configuration:GetAttribute(Constantes.ATTRIBUT_MANCHE) :: string?
	if manche == nil then
		warn(`[GestionnaireJeu] Attribut {Constantes.ATTRIBUT_MANCHE} introuvable sur la configuration`)
		return
	end

	local map: Instance? = ServerStorage:FindFirstChild(manche)
	if map == nil then
		warn(`[GestionnaireJeu] {manche} introuvable dans ServerStorage`)
		return
	end

	map.Parent = workspace
end

local function appliquerReglages(personnage: Model): ()
	ReglagesPersonnage.appliquer(personnage)
end

local function surArriveeJoueur(joueur: Player): ()
	joueur.CharacterAdded:Connect(appliquerReglages)

	if joueur.Character then
		task.spawn(appliquerReglages, joueur.Character)
	end
end

local function main(): ()
	chargerManche()

	Players.PlayerAdded:Connect(surArriveeJoueur)
	for _, joueur: Player in Players:GetPlayers() do
		surArriveeJoueur(joueur)
	end
end

main()