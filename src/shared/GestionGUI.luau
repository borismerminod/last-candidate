--!strict
-- Gère la GUI du joueur : le PlayerGui, la GUI de la manche en cours et son activation.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Constantes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Constantes"))

local playerGui: ScreenGui? = nil
local mancheGui: Instance? = nil
local tracksAnimation: {[string]: AnimationTrack} = {}
local trackEnCours: AnimationTrack? = nil

local GestionGUI = {}

-- Retourne le PlayerGui du joueur, en l'attend si nécessaire, puis le met en cache.
local function garantirPlayerGui(joueur: Player): ScreenGui
	if playerGui ~= nil then
		return playerGui
	end
	local gui: ScreenGui = joueur:WaitForChild(Constantes.NOM_PLAYERGUI) :: ScreenGui
	playerGui = gui
	return gui
end

-- Retourne l'enfant du PlayerGui portant le nom de la manche, puis le met en cache.
local function garantirMancheGui(joueur: Player, nomManche: string): Instance?
	if mancheGui ~= nil then
		return mancheGui
	end
	mancheGui = garantirPlayerGui(joueur):WaitForChild(nomManche,5)
	return mancheGui
end

local function jouerAnimation(joueur: Player, IDAnimation: string): ()
	local personnage: Model = joueur.Character or joueur.CharacterAdded:Wait()
	local humanoid: Humanoid = personnage:WaitForChild(Constantes.NOM_HUMANOID) :: Humanoid
	local animator: Animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	if tracksAnimation[IDAnimation] == nil then
		local animation: Animation = Instance.new("Animation")
		animation.AnimationId = IDAnimation
		tracksAnimation[IDAnimation] = animator:LoadAnimation(animation)
	end
	local track: AnimationTrack = tracksAnimation[IDAnimation]
	if trackEnCours ~= nil and trackEnCours ~= track then
		trackEnCours:Stop()
	end
	trackEnCours = track
	track:Play()
end

-- Retourne le PlayerGui du joueur (attend si nécessaire).
function GestionGUI.obtenirPlayerGui(joueur: Player): ScreenGui
	return garantirPlayerGui(joueur)
end

-- Retourne la GUI de la manche en cours (attend si nécessaire).
function GestionGUI.obtenirMancheGui(joueur: Player, nomManche: string): Instance?
	return garantirMancheGui(joueur, nomManche)
end

-- Active l'enfant du PlayerGui correspondant à la manche en cours.
function GestionGUI.activerManche(joueur: Player, nomManche: string): ()
	local enfant: ScreenGui? = garantirMancheGui(joueur, nomManche) :: ScreenGui?
	if enfant == nil then 
		return
	end
	enfant.Enabled = true

	GestionGUI.brancherApplaudir(joueur, nomManche)
	GestionGUI.brancherDanse(joueur, nomManche)
	GestionGUI.brancherExercice(joueur, nomManche)
	GestionGUI.brancherSaut(joueur, nomManche)
	GestionGUI.brancherSixSeven(joueur, nomManche)
	GestionGUI.brancherAssis(joueur, nomManche)
end

function GestionGUI.brancherApplaudir(joueur: Player, nomManche: string): ()
	local bouton: TextButton = (garantirMancheGui(joueur, nomManche) :: Instance):WaitForChild(Constantes.NOM_FRAME_MANCHE):WaitForChild("ApplauseButton") :: TextButton
	bouton.MouseButton1Click:Connect(function()
		print("Action choisie : Applaudir")
		jouerAnimation(joueur, Constantes.ID_ANIMATION_APPLAUDIR)
	end)
end

function GestionGUI.brancherDanse(joueur: Player, nomManche: string): ()
	local bouton: TextButton = (garantirMancheGui(joueur, nomManche) :: Instance):WaitForChild(Constantes.NOM_FRAME_MANCHE):WaitForChild("DanseButton") :: TextButton
	bouton.MouseButton1Click:Connect(function()
		print("Action choisie : Danse")
		jouerAnimation(joueur, Constantes.ID_ANIMATION_DANSE)
	end)
end

function GestionGUI.brancherExercice(joueur: Player, nomManche: string): ()
	local bouton: TextButton = (garantirMancheGui(joueur, nomManche) :: Instance):WaitForChild(Constantes.NOM_FRAME_MANCHE):WaitForChild("ExerciseButton") :: TextButton
	bouton.MouseButton1Click:Connect(function()
		print("Action choisie : Exercice")
		jouerAnimation(joueur, Constantes.ID_ANIMATION_EXERCICE)
	end)
end

function GestionGUI.brancherSaut(joueur: Player, nomManche: string): ()
	local bouton: TextButton = (garantirMancheGui(joueur, nomManche) :: Instance):WaitForChild(Constantes.NOM_FRAME_MANCHE):WaitForChild("JumpButton") :: TextButton
	bouton.MouseButton1Click:Connect(function()
		print("Action choisie : Saut")
		jouerAnimation(joueur, Constantes.ID_ANIMATION_SAUT)
	end)
end

function GestionGUI.brancherAssis(joueur: Player, nomManche: string): ()
	local bouton: TextButton = (garantirMancheGui(joueur, nomManche) :: Instance):WaitForChild(Constantes.NOM_FRAME_MANCHE):WaitForChild("SitButton") :: TextButton
	bouton.MouseButton1Click:Connect(function()
		print("Action choisie : S'asseoir")
		jouerAnimation(joueur, Constantes.ID_ANIMATION_ASSIS)
	end)
end

function GestionGUI.brancherSixSeven(joueur: Player, nomManche: string): ()
	local bouton: TextButton = (garantirMancheGui(joueur, nomManche) :: Instance):WaitForChild(Constantes.NOM_FRAME_MANCHE):WaitForChild("SixSevenButton") :: TextButton
	bouton.MouseButton1Click:Connect(function()
		print("Action choisie : Six Seven")
		jouerAnimation(joueur, Constantes.ID_ANIMATION_SIX_SEVEN)
	end)
end

return GestionGUI