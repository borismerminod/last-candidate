--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ConfigManche = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ConfigManche"))
local Constantes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Constantes"))

local DEFAUTS: {[string]: any} = Constantes.DEFAUTS_REGLAGES_PERSONNAGE :: {[string]: any}

local parametres: {[string]: any}? = nil

local ReglagesPersonnageServeur = {}

-- Initialise les paramètres de réglage s'ils ne l'ont pas encore été.
-- Charge la configuration ReglagesPersonnage de la manche via ConfigManche.
-- Repart des valeurs par défaut puis n'applique que les valeurs reçues dont le type correspond.
local function garantirParametres(): {[string]: any}
	if parametres ~= nil then
		return parametres
	end

	local nouveau: {[string]: any} = table.clone(DEFAUTS)
	local attributs: {[string]: any}? = ConfigManche.chargerConfiguration(Constantes.NOM_REGLAGES_PERSONNAGE)
	if attributs then
		for nom: string, valeur: any in attributs do
			if DEFAUTS[nom] ~= nil and typeof(valeur) == typeof(DEFAUTS[nom]) then
				nouveau[nom] = valeur
			end
		end
	end
	parametres = nouveau
	return nouveau
end

-- Retourne la vitesse de marche configurée pour la manche en cours.
function ReglagesPersonnageServeur.obtenirVitesseMarche(): number
	return garantirParametres().VitesseMarche
end

-- Retourne la hauteur de saut configurée pour la manche en cours.
function ReglagesPersonnageServeur.obtenirHauteurSaut(): number
	return garantirParametres().HauteurSaut
end

-- Indique si l'avance gauche/droite est autorisée par la manche en cours.
function ReglagesPersonnageServeur.obtenirAvanceGaucheDroite(): boolean
	return garantirParametres().AvanceGaucheDroite
end

-- Indique si l'avance avant/arrière est autorisée par la manche en cours.
function ReglagesPersonnageServeur.obtenirAvanceAvantArriere(): boolean
	return garantirParametres().AvanceAvantArriere
end

-- Applique les réglages au personnage donné.
-- personnage : le Model du joueur.
-- Pose les autorisations d'axes (AvanceGaucheDroite, AvanceAvantArriere) en attributs du personnage.
-- Récupère le Humanoid (5 s d'attente) et y applique WalkSpeed et le réglage de saut.
-- Saut impossible (hauteur 0) : UseJumpPower désactivé et JumpHeight remis à 0.
function ReglagesPersonnageServeur.appliquer(personnage: Model): ()
	local vitesseMarche: number = ReglagesPersonnageServeur.obtenirVitesseMarche()
	local hauteurSaut: number = ReglagesPersonnageServeur.obtenirHauteurSaut()

	--personnage:SetAttribute(Constantes.ATTRIBUT_AVANCE_GAUCHE_DROITE, ReglagesPersonnageServeur.obtenirAvanceGaucheDroite())
	--personnage:SetAttribute(Constantes.ATTRIBUT_AVANCE_AVANT_ARRIERE, ReglagesPersonnageServeur.obtenirAvanceAvantArriere())

	local humanoid: Humanoid? = personnage:WaitForChild(Constantes.NOM_HUMANOID, 5) :: Humanoid?
	if humanoid == nil then
		warn(`[ReglagesPersonnageServeur] Humanoid introuvable dans le personnage de {personnage.Name}`)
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

return ReglagesPersonnageServeur