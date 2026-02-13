local QBCore = exports['qb-core']:GetCoreObject()
local display = false

RegisterNetEvent("wienta-wiper:openUI", function()
    display = true
    SetNuiFocus(true, true)
    SendNUIMessage({type = "ui", status = true})
end)

RegisterNUICallback("close", function()
    display = false
    SetNuiFocus(false, false)
    SendNUIMessage({type = "ui", status = false})
end)

RegisterNUICallback("deleteItem", function(data)
    TriggerServerEvent("wienta-wiper:deleteItemGlobal", data.itemName)
    display = false
    SetNuiFocus(false, false)
    SendNUIMessage({type = "ui", status = false})
    QBCore.Functions.Notify(data.itemName .. " siliniyor...", "success")
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5)
        if display and IsControlJustReleased(0, 202) then
            ExecuteCommand("closeui") 
            display = false
            SetNuiFocus(false, false)
            SendNUIMessage({type = "ui", status = false})
        end
    end
end)