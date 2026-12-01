local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local art = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ArtDirection"))
local remotes = ReplicatedStorage:WaitForChild("ElevatorRemotes")
local profileEvent = remotes:WaitForChild("Profile")

local grade = Instance.new("ColorCorrectionEffect")
grade.Name = "Destination grade"
grade.Parent = Lighting

local bloom = Instance.new("BloomEffect")
bloom.Name = "Diffused practical lights"
bloom.Size = 18
bloom.Threshold = 0.93
bloom.Parent = Lighting

local reduceEffects, reduceMotion = false, false
local normalZoom = player.CameraMaxZoomDistance
local profileReceived = false
local lightTween, gradeTween
local tweenInfo = TweenInfo.new(0.42, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

local function apply(animate)
	local location = player:GetAttribute("ElevatorVisualScene")
	local scene = art.Scenes[location] or art.Scenes.terminal
	local zoomLimit = if location == "market" then 10 elseif location == "moon" then 20 else normalZoom
	player.CameraMaxZoomDistance = math.max(player.CameraMinZoomDistance, math.min(normalZoom, zoomLimit))
	if lightTween then
		lightTween:Cancel()
		gradeTween:Cancel()
		lightTween, gradeTween = nil, nil
	end
	Lighting.ClockTime = scene.clock
	bloom.Enabled = not reduceEffects and not reduceMotion
	bloom.Intensity = scene.bloom
	if animate and not reduceMotion then
		lightTween = TweenService:Create(Lighting, tweenInfo, scene.lighting)
		gradeTween = TweenService:Create(grade, tweenInfo, scene.grade)
		lightTween:Play()
		gradeTween:Play()
	else
		for property, value in pairs(scene.lighting) do
			Lighting[property] = value
		end
		for property, value in pairs(scene.grade) do
			grade[property] = value
		end
	end
end

player:GetAttributeChangedSignal("ElevatorVisualScene"):Connect(function()
	apply(true)
end)
profileEvent.OnClientEvent:Connect(function(profile)
	profileReceived = true
	local settings = profile.settings or {}
	local effects, motion = settings.reduceEffects == true, settings.reduceFlashing == true
	if effects ~= reduceEffects or motion ~= reduceMotion then
		reduceEffects, reduceMotion = effects, motion
		apply(false)
	end
end)

apply(false)
task.delay(1.2, function()
	if not profileReceived then
		remotes.Action:FireServer("sync")
	end
end)
