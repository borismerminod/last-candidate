local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ConfigManche = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ConfigManche"))
local ReglagesPersonnage = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ReglagesPersonnage"))

local HAUTEUR_SAUT = 0
local ServerStorage = game:GetService("ServerStorage")

const CONF = "Configuration"
const CONF_PERSO = "ReglagesPersonnage"
const CONF_MANCHE = "Manche"
const CONF_PERSO_VITESSE = "VitesseMarche"
const CONF_PERSO_SAUT = "HauteurSaut"
const CONF_PERSO_AVANCE_GD = "AvanceGaucheDroite"
const CONF_PERSO_AVANCE_AV_AR = "AvanceAvantArriere"


-- Applique les réglages de la manche en cours au personnage qui vient d'apparaître.
-- personnage : le Model du joueur.
-- Lit vitesse de marche, hauteur de saut et autorisations de déplacement dans ReglagesPersonnage.
-- Pose les autorisations d'axes comme attributs du personnage pour que le client puisse les lire.
-- Affiche un avertissement et s'arrête si la map, les réglages ou le Humanoid est introuvable.
local function appliquerReglages(personnage)
	local humanoid = personnage:WaitForChild("Humanoid", 5)
	ReglagesPersonnage.appliquer(personnage)
end

-- Applique les réglages à chaque apparition du personnage d'un joueur (arrivée, Reset, réapparition).
-- joueur : le Player concerné.
-- Traite aussi le personnage déjà présent au démarrage du script.
local function surArriveeJoueur(joueur)
	joueur.CharacterAdded:Connect(appliquerReglages)

	if joueur.Character then
		task.spawn(appliquerReglages, joueur.Character)
	end
end

Players.PlayerAdded:Connect(surArriveeJoueur)

for _, joueur in Players:GetPlayers() do
	surArriveeJoueur(joueur)
end
