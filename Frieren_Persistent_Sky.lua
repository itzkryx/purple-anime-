-- FRIEREN SKYBOX
-- Persistent sky loader | iPad / Delta
-- Keep the six frieren_*.png files beside this script in the executor workspace.

local env = (getgenv and getgenv()) or _G
local KEY = "__FRIEREN_PERSISTENT_SKY"

if env[KEY] then
    env[KEY].running = false
    if env[KEY].connection then
        pcall(function() env[KEY].connection:Disconnect() end)
    end
end

local asset = getcustomasset or getsynasset
if not (isfile and asset) then
    warn("Missing isfile or custom-asset API.")
    return
end

local faces = {
    SkyboxBk = "frieren_bk.png",
    SkyboxDn = "frieren_dn.png",
    SkyboxFt = "frieren_ft.png",
    SkyboxLf = "frieren_lf.png",
    SkyboxRt = "frieren_rt.png",
    SkyboxUp = "frieren_up.png",
}

local state = {running = true}
env[KEY] = state

for property, filename in pairs(faces) do
    if not isfile(filename) then
        warn("Missing sky face: " .. filename)
        state.running = false
        return
    end
end

local Lighting = game:GetService("Lighting")
local busy = false

local function applySky()
    if not state.running or busy then return end
    busy = true

    local sky = Lighting:FindFirstChild("FrierenPersistentSky")
    if not sky or not sky:IsA("Sky") then
        for _, obj in ipairs(Lighting:GetChildren()) do
            if obj:IsA("Sky") then obj:Destroy() end
        end
        sky = Instance.new("Sky")
        sky.Name = "FrierenPersistentSky"
    end

    for property, filename in pairs(faces) do
        local ok, result = pcall(asset, filename)
        if ok then
            pcall(function() sky[property] = result end)
        else
            warn("Could not load " .. filename)
        end
    end

    sky.Parent = Lighting
    busy = false
end

applySky()

state.connection = Lighting.ChildAdded:Connect(function(obj)
    if state.running and obj:IsA("Sky") and obj.Name ~= "FrierenPersistentSky" then
        task.defer(applySky)
    end
end)

for _, delayTime in ipairs({0.5, 1.5, 3, 6}) do
    task.delay(delayTime, function()
        if state.running then applySky() end
    end)
end
