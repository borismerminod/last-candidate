local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConfigManche = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ConfigManche"))
local GestionGUI = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GestionGUI"))

local NOM_ATTRIBUT_MANCHE = "Manche"

local function obtenirNomManche()
	return ConfigManche.getConfiguration():GetAttribute(NOM_ATTRIBUT_MANCHE)
end

local function surArriveeJoueur()
	local nomManche = obtenirNomManche()
	if not nomManche then
		warn("[ActiverManche] Aucune manche n'est configurée")
		return
	end

	GestionGUI.activerManche(Players.LocalPlayer, nomManche)
end

surArriveeJoueur()