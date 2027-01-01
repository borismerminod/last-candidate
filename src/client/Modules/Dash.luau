--!strict

local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")

local VITESSE_PROPULSION: number = 100 -- studs/s, maintenue pendant toute la propulsion
local DUREE_PROPULSION: number = 0.15 -- secondes
local TEMPS_RECHARGE: number = 1.5
local NOM_ACTION: string = "Dash"

local joueur: Player? = nil
local dernierDash: number = 0
local actionBindiee: boolean = false
local connexionJumpRequest: RBXScriptConnection? = nil

local Dash = {}

-- Point d'entrée appelé par le ContextActionService quand une entrée est déclenchée.
-- Ignore les états d'entrée autres que l'appui initial (Begin).
-- Retourne Pass pour laisser passer l'entrée, Sink pour bloquer le saut par défaut.
local function gererAppui(
	_actionName: string,
	inputState: Enum.UserInputState,
	_inputObject: InputObject
): Enum.ContextActionResult
	if inputState ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	Dash.surAction()
	return Enum.ContextActionResult.Sink
end

-- Active la surcharge du saut pour le joueur donné en paramètre.
-- Bind l'action Dash sur la touche Espace et le bouton A de manette via le ContextActionService.
-- Connecte aussi JumpRequest pour capter le bouton de saut mobile (non capturable via BindAction).
-- Remet le cooldown à zéro pour que le premier appui déclenche un dash immédiat.
-- Débinde proprement une éventuelle activation précédente avant de repartir.
function Dash.demarrer(joueurAssocie: Player): ()
	if actionBindiee then
		Dash.arret()
	end
	joueur = joueurAssocie
	dernierDash = -math.huge
	actionBindiee = true
	ContextActionService:BindAction(NOM_ACTION, gererAppui, true, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
	connexionJumpRequest = UserInputService.JumpRequest:Connect(Dash.surAction)
end

-- Désactive la surcharge du saut et restaure le comportement par défaut.
-- Unbind l'action Dash du ContextActionService et déconnecte JumpRequest.
-- Réinitialise l'état interne (joueur, date du dernier dash, indicateur de bind).
function Dash.arret(): ()
	if connexionJumpRequest ~= nil then
		connexionJumpRequest:Disconnect()
		connexionJumpRequest = nil
	end
	if actionBindiee then
		ContextActionService:UnbindAction(NOM_ACTION)
	end
	joueur = nil
	dernierDash = 0
	actionBindiee = false
end

-- Appelée au moment de l'appui sur le bouton de saut.
-- Vérifie le cooldown : ne fait rien si le temps de recharge n'est pas écoulé.
-- Sinon enregistre la nouvelle date du dernier dash et déclenche la propulsion.
function Dash.surAction(): ()
	local maintenant = os.clock()
	if maintenant - dernierDash < TEMPS_RECHARGE then
		return
	end
	dernierDash = maintenant
	Dash.propulser()
end

-- Projette le personnage du joueur dans la direction où il regarde.
-- Récupère la direction via le CFrame.LookVector du HumanoidRootPart, ramenée à l'horizontale.
-- Pose une LinearVelocity en mode Plane : vitesse horizontale VITESSE_PROPULSION pendant DUREE_PROPULSION,
-- la vitesse verticale reste libre (la gravité agit pendant le dash).
-- Ne fait rien si le joueur, le personnage ou le HumanoidRootPart est absent.
function Dash.propulser(): ()
	local joueurActuel = joueur
	if joueurActuel == nil then
		return
	end
	local personnage = joueurActuel.Character
	if personnage == nil then
		return
	end
	local racine = personnage:FindFirstChild("HumanoidRootPart") :: BasePart?
	if racine == nil then
		return
	end
	local racineValide: BasePart = racine
	local regard = racineValide.CFrame.LookVector
	local direction = Vector2.new(regard.X, regard.Z)
	if direction.Magnitude < 0.01 then
		return
	end

	local attache = Instance.new("Attachment")
	attache.Parent = racineValide

	local elan = Instance.new("LinearVelocity")
	elan.Attachment0 = attache
	elan.RelativeTo = Enum.ActuatorRelativeTo.World
	elan.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	elan.PrimaryTangentAxis = Vector3.xAxis
	elan.SecondaryTangentAxis = Vector3.zAxis
	elan.PlaneVelocity = direction.Unit * VITESSE_PROPULSION
	elan.MaxForce = math.huge
	elan.Parent = racineValide

	task.delay(DUREE_PROPULSION, function()
		elan:Destroy()
		attache:Destroy()
	end)
end

return Dash