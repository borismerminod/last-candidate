--!strict
local Constantes = {}

Constantes.NOM_CONFIGURATION = "Configuration"
Constantes.ATTRIBUT_MANCHE = "Manche"

Constantes.NOM_REGLAGES_PERSONNAGE = "ReglagesPersonnage"
Constantes.ATTRIBUT_VITESSE_MARCHE = "VitesseMarche"
Constantes.ATTRIBUT_HAUTEUR_SAUT = "HauteurSaut"
Constantes.ATTRIBUT_AVANCE_GAUCHE_DROITE = "AvanceGaucheDroite"
Constantes.ATTRIBUT_AVANCE_AVANT_ARRIERE = "AvanceAvantArriere"

Constantes.NOM_REGLAGES_CAMERA = "ReglagesCamera"
Constantes.ATTRIBUT_TYPE_CAMERA = "Type"
Constantes.TYPE_CAMERA_FIXE = "Fixe"
Constantes.TYPE_CAMERA_MOBILE = "Mobile"
Constantes.ATTRIBUT_REPERE_CAMERA = "RepereCamera"

Constantes.ATTRIBUT_UTILISER_DASH = "UtiliserDash"

Constantes.ATTRIBUT_DIRECTION_GAUCHE_DROITE = "DirectionGaucheDroite"
Constantes.ATTRIBUT_DIRECTION_AVANT_ARRIERE = "DirectionAvantArriere"

Constantes.NOM_PLAYERGUI = "PlayerGui"
Constantes.NOM_FRAME_MANCHE = "Frame"
Constantes.NOM_HUMANOID = "Humanoid"
Constantes.NOM_ROOTPART_PERSONNAGE = "HumanoidRootPart"
Constantes.NOM_RENDERSTEP_CAMERA = "CameraManche"

Constantes.ID_ANIMATION_APPLAUDIR = "rbxassetid://507770677"
Constantes.ID_ANIMATION_DANSE = "rbxassetid://507771019"
Constantes.ID_ANIMATION_EXERCICE = "rbxassetid://507765644"
Constantes.ID_ANIMATION_SAUT = "rbxassetid://507765000"
Constantes.ID_ANIMATION_ASSIS = "rbxassetid://2506281703"
Constantes.ID_ANIMATION_SIX_SEVEN = "rbxassetid://507770239"

Constantes.DEFAUTS_REGLAGES_PERSONNAGE = {
	VitesseMarche = 16,
	HauteurSaut = 0,
	AvanceGaucheDroite = true,
	AvanceAvantArriere = true,
}

Constantes.DEFAUTS_CAMERA_FIXE = {
	ChampDeVision = 50,
}

Constantes.DEFAUTS_CAMERA_MOBILE = {
	Angle = 60,
	Distance = 55,
	ChampDeVision = 50,
}

Constantes.VITESSE_SUIVI_CAMERA_MOBILE = 10

return Constantes