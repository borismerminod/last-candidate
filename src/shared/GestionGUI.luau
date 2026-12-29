-- Gère la GUI du joueur : le PlayerGui, la GUI de la manche en cours et son activation.

local playerGui = nil
local mancheGui = nil
local CONST_FRAME = "Frame"
local ID_ANIMATION_APPLAUDIR = "rbxassetid://507770677"
local ID_ANIMATION_DANSE = "rbxassetid://507771019"
local ID_ANIMATION_EXERCICE = "rbxassetid://507765644"
local ID_ANIMATION_SAUT = "rbxassetid://507765000"
local ID_ANIMATION_ASSIS = "rbxassetid://2506281703"
local ID_ANIMATION_SIX_SEVEN = "rbxassetid://507770239"
local tracksAnimation = {}
local trackEnCours = nil

local GestionGUI = {}

-- Retourne le PlayerGui du joueur, en l'attend si nécessaire, puis le met en cache.
local function garantirPlayerGui(joueur)
	if playerGui ~= nil then
		return playerGui
	end
	playerGui = joueur:WaitForChild("PlayerGui")
	return playerGui
end

-- Retourne l'enfant du PlayerGui portant le nom de la manche, puis le met en cache.
local function garantirMancheGui(joueur, nomManche)
	if mancheGui ~= nil then
		return mancheGui
	end
	mancheGui = garantirPlayerGui(joueur):WaitForChild(nomManche)
	return mancheGui
end

local function jouerAnimation(joueur, IDAnimation)
	local personnage = joueur.Character or joueur.CharacterAdded:Wait()
	local humanoid = personnage:WaitForChild("Humanoid")
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	if tracksAnimation[IDAnimation] == nil then
		local animation = Instance.new("Animation")
		animation.AnimationId = IDAnimation
		tracksAnimation[IDAnimation] = animator:LoadAnimation(animation)
	end
	local track = tracksAnimation[IDAnimation]
	if trackEnCours ~= nil and trackEnCours ~= track then
		trackEnCours:Stop()
	end
	trackEnCours = track
	track:Play()
end

-- Retourne le PlayerGui du joueur (attend si nécessaire).
function GestionGUI.obtenirPlayerGui(joueur)
	return garantirPlayerGui(joueur)
end

-- Retourne la GUI de la manche en cours (attend si nécessaire).
function GestionGUI.obtenirMancheGui(joueur, nomManche)
	return garantirMancheGui(joueur, nomManche)
end

-- Active l'enfant du PlayerGui correspondant à la manche en cours.
function GestionGUI.activerManche(joueur, nomManche)
	local enfant = garantirMancheGui(joueur, nomManche)
	enfant.Enabled = true

	GestionGUI.brancherApplaudir(joueur, nomManche)
	GestionGUI.brancherDanse(joueur, nomManche)
	GestionGUI.brancherExercice(joueur, nomManche)
	GestionGUI.brancherSaut(joueur, nomManche)
	GestionGUI.brancherSixSeven(joueur, nomManche)
	GestionGUI.brancherAssis(joueur, nomManche)
end

function GestionGUI.brancherApplaudir(joueur, nomManche)
	local bouton = garantirMancheGui(joueur, nomManche):WaitForChild(CONST_FRAME):WaitForChild("ApplauseButton")
	bouton.MouseButton1Click:Connect(function()
		print("Action choisie : Applaudir")
		jouerAnimation(joueur, ID_ANIMATION_APPLAUDIR)
	end)
end

function GestionGUI.brancherDanse(joueur, nomManche)
	local bouton = garantirMancheGui(joueur, nomManche):WaitForChild(CONST_FRAME):WaitForChild("DanseButton")
	bouton.MouseButton1Click:Connect(function()
		print("Action choisie : Danse")
		jouerAnimation(joueur, ID_ANIMATION_DANSE)
	end)
end

function GestionGUI.brancherExercice(joueur, nomManche)
	local bouton = garantirMancheGui(joueur, nomManche):WaitForChild(CONST_FRAME):WaitForChild("ExerciseButton")
	bouton.MouseButton1Click:Connect(function()
		print("Action choisie : Exercice")
		jouerAnimation(joueur, ID_ANIMATION_EXERCICE)
	end)
end

function GestionGUI.brancherSaut(joueur, nomManche)
	local bouton = garantirMancheGui(joueur, nomManche):WaitForChild(CONST_FRAME):WaitForChild("JumpButton")
	bouton.MouseButton1Click:Connect(function()
		print("Action choisie : Saut")
		jouerAnimation(joueur, ID_ANIMATION_SAUT)
	end)
end

function GestionGUI.brancherAssis(joueur, nomManche)
	local bouton = garantirMancheGui(joueur, nomManche):WaitForChild(CONST_FRAME):WaitForChild("SitButton")
	bouton.MouseButton1Click:Connect(function()
		print("Action choisie : S'asseoir")
		jouerAnimation(joueur, ID_ANIMATION_ASSIS)
	end)
end

function GestionGUI.brancherSixSeven(joueur, nomManche)
	local bouton = garantirMancheGui(joueur, nomManche):WaitForChild(CONST_FRAME):WaitForChild("SixSevenButton")
	bouton.MouseButton1Click:Connect(function()
		print("Action choisie : Six Seven")
		jouerAnimation(joueur, ID_ANIMATION_SIX_SEVEN)
	end)
end

return GestionGUI