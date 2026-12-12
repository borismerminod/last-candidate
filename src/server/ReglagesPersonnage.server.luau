-- Réglages appliqués à chaque personnage : saut bloqué (manche 1, décision K2)
-- et vitesse de marche (P6).
-- Plus tard, avec l'enchaînement des manches, ces réglages dépendront de la manche en cours.

local Players = game:GetService("Players")

local HAUTEUR_SAUT = 0
local ServerStorage = game:GetService("ServerStorage")
local reglages = ServerStorage:WaitForChild("ReglagesPersonnage")

local function appliquerReglages(personnage)
	local humanoid = personnage:WaitForChild("Humanoid")
	humanoid.UseJumpPower = false
	humanoid.JumpHeight = HAUTEUR_SAUT
	humanoid.WalkSpeed = reglages:GetAttribute("VitesseMarche") or 16

	print(`{humanoid.WalkSpeed}`)
end

local function surArriveeJoueur(joueur)
	-- À chaque apparition (arrivée, Reset, réapparition)
	joueur.CharacterAdded:Connect(appliquerReglages)

	-- Personnage déjà présent avant que le script ne démarre
	if joueur.Character then
		task.spawn(appliquerReglages, joueur.Character)
	end
end

Players.PlayerAdded:Connect(surArriveeJoueur)

-- Joueurs déjà connectés avant que le script ne démarre
for _, joueur in Players:GetPlayers() do
	surArriveeJoueur(joueur)
end
