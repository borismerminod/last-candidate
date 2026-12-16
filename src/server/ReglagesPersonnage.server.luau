-- Réglages appliqués à chaque personnage : saut bloqué (manche 1, décision K2)
-- et vitesse de marche (P6).
-- Plus tard, avec l'enchaînement des manches, ces réglages dépendront de la manche en cours.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HAUTEUR_SAUT = 0
local ServerStorage = game:GetService("ServerStorage")

const CONF = "Configuration"
const CONF_PERSO = "ReglagesPersonnage"
const CONF_MANCHE = "Manche"
const CONF_PERSO_VITESSE = "VitesseMarche"
const CONF_PERSO_SAUT = "HauteurSaut"
const CONF_PERSO_AVANCE_GD = "AvanceGaucheDroite"
const CONF_PERSO_AVANCE_AV_AR = "AvanceAvantArriere"

-- Lit une autorisation de déplacement (case à cocher) : autorisé si l'attribut manque
local function lireAutorisation(reglages, nom)
	local valeur = reglages:GetAttribute(nom)
	if valeur == nil then
		return true
	end
	if typeof(valeur) ~= "boolean" then
		warn(`[ReglagesPersonnage] {nom} doit être de type boolean (case à cocher), reçu : {valeur}`)
		return true
	end
	return valeur
end

local function appliquerReglages(personnage)
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	if shared == nil then 
		warn("Dossier shared non trouvé")
		return
	end
	
	local configuration = shared:FindFirstChild(CONF)
	if configuration == nil then 
		warn("Dossier de réglages non trouvé")
		return
	end
	
	local manche = configuration:GetAttribute(CONF_MANCHE)
	if manche == nil then
		warn("Aucune manche en cours")
		return
	end
	
	-- La map est sortie de ServerStorage par ChargerManche : on lui laisse 5 s
	local map  = workspace:WaitForChild(manche, 5)
	if map == nil then
		warn("Map introuvable")
		return
	end
	
	local reglages = map:FindFirstChild(CONF_PERSO)	
	if reglages == nil then
		warn("Aucun dossier de réglaegs de personnage")
		return
	end
	
	print(reglages)
	
	local vitesseMarche = reglages:GetAttribute(CONF_PERSO_VITESSE) or 16
	local hauteurSaut = reglages:GetAttribute(CONF_PERSO_SAUT) or 0
	local avanceGaucheDroite = lireAutorisation(reglages, CONF_PERSO_AVANCE_GD)
	local avanceAvantArriere = lireAutorisation(reglages, CONF_PERSO_AVANCE_AV_AR)

	local humanoid = personnage:WaitForChild("Humanoid", 5)

	if humanoid == nil then
		warn("Humanoid introuvable dans le personnage de " .. personnage.Name)
		return
	end

	-- Autorisations de déplacement : posées sur le personnage, le client les lit
	-- pour filtrer ses commandes (le serveur ne reçoit pas les touches du joueur)
	personnage:SetAttribute(CONF_PERSO_AVANCE_GD, avanceGaucheDroite)
	personnage:SetAttribute(CONF_PERSO_AVANCE_AV_AR, avanceAvantArriere)
	
	humanoid.WalkSpeed = vitesseMarche
	humanoid.JumpPower = hauteurSaut
	if hauteurSaut > 0 then
		humanoid.UseJumpPower = true
		humanoid.JumpHeight = 8.25
	else
		humanoid.JumpHeight = 0
		humanoid.UseJumpPower = false
	end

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
