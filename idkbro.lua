local function equipTool()
    if player.Character and player.Character:FindFirstChild(TOOL_NAME) then 
        return true 
    end
    
    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        local tool = backpack:FindFirstChild(TOOL_NAME)
        if tool then
            local humanoid = player.Character:FindFirstChild("Humanoid")
            if humanoid then
                pcall(function()
                    humanoid:EquipTool(tool)
                end)
                task.wait(0.2)
                return true
            end
        end
    end
    return false
end

local function startSpamClicking()
    if clickLoop then return end
    
    clickLoop = runService.Heartbeat:Connect(function()
        if not knifing then return end
        
        local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
        if tool then
            -- Multi-method clicking for best compatibility
            pcall(function() tool:Activate() end)
            pcall(function() mouse1click() end)
            pcall(function()
                local VIM = game:GetService("VirtualInputManager")
                VIM:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end)
        end
        
        task.wait(clickSpeed)
    end)
end

local function stopSpamClicking()
    if clickLoop then
        clickLoop:Disconnect()
        clickLoop = nil
    end
end

local function pickRandomTarget()
    local validPlayers = {}
    
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character and plr.Character.Parent == workspace then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            local hum = plr.Character:FindFirstChild("Humanoid")
            
            if hrp and hum and hum.Health > 0 and not plr.Character:FindFirstChildOfClass("ForceField") then
                if not attackedPlayers[plr.UserId] or (tick() - attackedPlayers[plr.UserId]) > 5 then
                    table.insert(validPlayers, plr)
                end
            end
        end
    end
    
    if #validPlayers > 0 then
        return validPlayers[math.random(1, #validPlayers)]
    end
    return nil
end

local function followTarget(targetPlayer)
    if not targetPlayer or not targetPlayer.Character then return end
    
    local targetHRP = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not targetHRP then return end
    
    local startTime = tick()
    local duration = 3 -- Follow for 3 seconds or until they die
    
    while knifing and (tick() - startTime) < duration do
        -- Check if target still valid
        if not targetPlayer.Character or not targetPlayer.Character:FindFirstChild("Humanoid") or targetPlayer.Character.Humanoid.Health <= 0 then
            break
        end
        
        targetHRP = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not targetHRP then break end
        
        local myHRP = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not myHRP then break end
        
        -- Position under target
        local targetPos = targetHRP.Position
        local belowPos = Vector3.new(targetPos.X, targetPos.Y - UNDER_OFFSET, targetPos.Z)
        
        -- Void protection
        if belowPos.Y < 10 then
            belowPos = Vector3.new(targetPos.X, 10, targetPos.Z)
        end
        
        -- Face target while below them
        local lookAt = CFrame.lookAt(belowPos, targetPos)
        myHRP.CFrame = lookAt
        
        task.wait(0.05)
    end
    
    attackedPlayers[targetPlayer.UserId] = tick()
end

local function autofarmLoop()
    task.wait(0.5)
    equipTool()
    task.wait(0.3)
    
    startSpamClicking()
    
    while knifing do
        if not (player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0) then
            task.wait(2)
            continue
        end
        
        local target = pickRandomTarget()
        
        if target then
            print("🎯 Targeting:", target.Name)
            followTarget(target)
        else
            attackedPlayers = {}
            task.wait(2)
        end
        
        task.wait(0.1)
    end
    
    stopSpamClicking()
end

local function toggleAutofarm()
    knifing = not knifing
    
    if knifing then
        if not (player.Character and player.Character:FindFirstChild("HumanoidRootPart")) then
            knifing = false
            return
        end
        
        attackedPlayers = {}
        enableAutofarmNoclip()
        
        if autofarmCoroutine then
            pcall(function() coroutine.close(autofarmCoroutine) end)
        end
        autofarmCoroutine = coroutine.create(autofarmLoop)
        coroutine.resume(autofarmCoroutine)
        
        print("✅ Autofarm started!")
    else
        disableAutofarmNoclip()
        stopSpamClicking()
        
        if autofarmCoroutine then
            pcall(function() coroutine.close(autofarmCoroutine) end)
            autofarmCoroutine = nil
        end
        
        print("❌ Autofarm stopped!")
    end
end
