local QBCore = exports['qb-core']:GetCoreObject()

local function IsAuthorized(source)
    local identifiers = GetPlayerIdentifiers(source)
    local discordId = nil
    for _, v in pairs(identifiers) do
        if string.find(v, "discord:") then discordId = v break end
    end
    for _, adminId in pairs(Config.Admins) do
        if discordId == adminId then return true end
    end
    return false
end

-- KOMUT: /openinventory [ID]
QBCore.Commands.Add("openinventory", "Oyuncu Envanteri Aç", {{name="id", help="Oyuncu ID"}}, false, function(source, args)
    local src = source
    local targetId = tonumber(args[1])
    if IsAuthorized(src) then
        if targetId then
            exports.ox_inventory:forceOpenInventory(src, 'player', targetId)
        else
            TriggerClientEvent('QBCore:Notify', src, "Geçerli bir ID girin!", "error")
        end
    end
end)

-- KOMUT: /itemsil
QBCore.Commands.Add("itemsil", "Global Silme Paneli", {}, false, function(source)
    if IsAuthorized(source) then
        TriggerClientEvent("wienta-wiper:openUI", source)
    end
end)

RegisterNetEvent("wienta-wiper:deleteItemGlobal", function(itemName)
    local src = source
    if not IsAuthorized(src) then return end
    if not itemName or itemName == "" then return end

    -- 1. ADIM: Aktif oyuncuları temizle (ox_inventory exportlarını kullanmak en güvenlisidir)
    local players = QBCore.Functions.GetPlayers()
    for _, playerSrc in pairs(players) do
        local count = exports.ox_inventory:GetItemCount(playerSrc, itemName)
        if count > 0 then
            exports.ox_inventory:RemoveItem(playerSrc, itemName, count)
        end
    end

    exports.oxmysql:execute('SELECT name, data FROM ox_inventory WHERE data LIKE ?', {"%"..itemName.."%"}, function(results)
        if results then
            for i = 1, #results do
                local row = results[i]
                local invData = json.decode(row.data)
                local changed = false

                if invData then
                    -- ox_inventory genellikle array veya object döner, o yüzden her iki ihtimali de kontrol eder
                    for slot, item in pairs(invData) do
                        if item and item.name == itemName then 
                            invData[slot] = nil 
                            changed = true 
                        end
                    end

                    if changed then
                        exports.oxmysql:execute('UPDATE ox_inventory SET data = ? WHERE name = ?', {json.encode(invData), row.name})
                    end
                end
            end
        end
    end)


    exports.oxmysql:execute('SELECT citizenid, inventory FROM players WHERE inventory LIKE ?', {"%"..itemName.."%"}, function(results)
        if results then
            for i = 1, #results do
                local row = results[i]
                local playerInv = json.decode(row.inventory)
                local changed = false

                if playerInv then
                    for slot, item in pairs(playerInv) do
                        if item and item.name == itemName then 
                            playerInv[slot] = nil 
                            changed = true 
                        end
                    end

                    if changed then
                        exports.oxmysql:execute('UPDATE players SET inventory = ? WHERE citizenid = ?', {json.encode(playerInv), row.citizenid})
                    end
                end
            end
        end
    end)

    print("^1[WientaDev]^7 " .. itemName .. " için global temizlik tamamlandı.")
end)