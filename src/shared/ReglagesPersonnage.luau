local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ConfigManche = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ConfigManche"))


local CONF_PERSO = "ReglagesPersonnage"
local CONF_VITESSE_MARCHE = "VitesseMarche"
local CONF_HAUTEUR_SAUT = "HauteurSaut"
local CONF_AVANCE_GD = "AvanceGaucheDroite"
local CONF_AVANCE_AV_AR = "AvanceAvantArriere"

local DEFAUTS = {
	VitesseMarche = 16,
	HauteurSaut = 0,
	AvanceGaucheDroite = true,
	AvanceAvantArriere = true,
}

local parametres = nil

local ReglagesPersonnage = {}

-- Initialise les paramètres de réglage s'ils ne l'ont pas encore été.
-- Charge la configuration ReglagesPersonnage de la manche via ConfigManche.
-- Repart des valeurs par défaut puis n'applique que les valeurs reçues dont le type correspond.
local function garantirParametres()
	if parametres ~= nil then
		return
	end

	parametres = table.clone(DEFAUTS)
	local attributs = ConfigManche.chargerConfiguration(CONF_PERSO)
	if attributs then
		for nom, valeur in attributs do
			if DEFAUTS[nom] ~= nil and typeof(valeur) == typeof(DEFAUTS[nom]) then
				parametres[nom] = valeur
			end
		end
	end
end

-- Retourne la vitesse de marche configurée pour la manche en cours.
function ReglagesPersonnage.obtenirVitesseMarche()
	garantirParametres()
	return parametres.VitesseMarche
end

-- Retourne la hauteur de saut configurée pour la manche en cours.
function ReglagesPersonnage.obtenirHauteurSaut()
	garantirParametres()
	return parametres.HauteurSaut
end

-- Indique si l'avance gauche/droite est autorisée par la manche en cours.
function ReglagesPersonnage.obtenirAvanceGaucheDroite()
	garantirParametres()
	return parametres.AvanceGaucheDroite
end

-- Indique si l'avance avant/arrière est autorisée par la manche en cours.
function ReglagesPersonnage.obtenirAvanceAvantArriere()
	garantirParametres()
	return parametres.AvanceAvantArriere
end

-- Applique les réglages au personnage donné.
-- personnage : le Model du joueur.
-- Pose les autorisations d'axes (AvanceGaucheDroite, AvanceAvantArriere) en attributs du personnage.
-- Récupère le Humanoid (5 s d'attente) et y applique WalkSpeed et le réglage de saut.
-- Saut impossible (hauteur 0) : UseJumpPower désactivé et JumpHeight remis à 0.
function ReglagesPersonnage.appliquer(personnage)
	local vitesseMarche = ReglagesPersonnage.obtenirVitesseMarche()
	local hauteurSaut = ReglagesPersonnage.obtenirHauteurSaut()

	--personnage:SetAttribute(CONF_AVANCE_GD, ReglagesPersonnage.obtenirAvanceGaucheDroite())
	--personnage:SetAttribute(CONF_AVANCE_AV_AR, ReglagesPersonnage.obtenirAvanceAvantArriere())

	local humanoid = personnage:WaitForChild("Humanoid", 5)
	if humanoid == nil then
		warn(`[ReglagesPersonnage] Humanoid introuvable dans le personnage de {personnage.Name}`)
		return
	end

	humanoid.WalkSpeed = vitesseMarche
	if hauteurSaut > 0 then
		humanoid.UseJumpPower = true
		humanoid.JumpPower = hauteurSaut
	else
		humanoid.UseJumpPower = false
		humanoid.JumpHeight = 0
	end
end

return ReglagesPersonnage