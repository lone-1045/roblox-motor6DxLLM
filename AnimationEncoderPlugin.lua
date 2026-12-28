-- Roblox Studio Plugin: KeyframeSequence -> compact Motor6D JSON
-- Select exactly one KeyframeSequence before clicking the toolbar button.

local Selection = game:GetService("Selection")
local HttpService = game:GetService("HttpService")

local toolbar = plugin:CreateToolbar("Motor6D Animation Tools")
local button = toolbar:CreateButton("Export Motor6D", "Export selected KeyframeSequence as compact JSON", "")
button.ClickableWhenViewportHidden = true

local function round(n, places)
    local scale = 10 ^ places
    return math.round(n * scale) / scale
end

local function cfData(cf)
    local x, y, z,
        r00, r01, r02,
        r10, r11, r12,
        r20, r21, r22 = cf:GetComponents()
    return {
        round(x, 4), round(y, 4), round(z, 4),
        round(r00, 4), round(r01, 4), round(r02, 4),
        round(r10, 4), round(r11, 4), round(r12, 4),
        round(r20, 4), round(r21, 4), round(r22, 4)
    }
end

local function sameFrame(a, b)
    if not a or not b then return false end
    for i = 1, 12 do
        if a[i] ~= b[i] then return false end
    end
    return true
end

local function fail(message)
    warn("[Motor6D Encoder] " .. message)
end

local function encode()
    local selected = Selection:Get()
    if #selected ~= 1 or not selected[1]:IsA("KeyframeSequence") then
        fail("Select exactly one KeyframeSequence.")
        return
    end

    local sequence = selected[1]
    local keyframes = sequence:GetKeyframes()
    if #keyframes == 0 then
        fail("The selected KeyframeSequence has no keyframes.")
        return
    end

    local payload = {
        version = 1,
        length = 0,
        loop = sequence.Loop,
        joints = {}
    }

    local rows = {}
    local originalIndex = 0
    for _, keyframe in ipairs(keyframes) do
        payload.length = math.max(payload.length, keyframe.Time)
        for _, pose in ipairs(keyframe:GetDescendants()) do
            if pose:IsA("Pose") then
                originalIndex += 1
                local joint = pose.Name
                local t = round(keyframe.Time, 4)
                local cf = cfData(pose.CFrame)
                table.insert(rows, {
                    joint = joint,
                    t = t,
                    cf = cf,
                    style = pose.EasingStyle.Name,
                    dir = pose.EasingDirection.Name,
                    index = originalIndex
                })
            end
        end
    end

    table.sort(rows, function(a, b)
        if a.t ~= b.t then return a.t < b.t end
        if a.joint ~= b.joint then return a.joint < b.joint end
        return a.index < b.index
    end)

    local previous = {}
    for _, row in ipairs(rows) do
        local last = previous[row.joint]
        if not sameFrame(last, row.cf) then
            payload.joints[row.joint] = payload.joints[row.joint] or {}
            table.insert(payload.joints[row.joint], {
                t = row.t,
                cf = row.cf,
                s = row.style,
                d = row.dir
            })
            previous[row.joint] = row.cf
        end
    end

    for joint, frames in pairs(payload.joints) do
        if #frames < 2 then
            payload.joints[joint] = nil
        end
    end

    local encoded = HttpService:JSONEncode(payload)
    print("[Motor6D Encoder] " .. sequence:GetFullName())
    print(encoded)
    if setclipboard then
        setclipboard(encoded)
        print("[Motor6D Encoder] JSON copied to clipboard.")
    end
end

button.Click:Connect(encode)
