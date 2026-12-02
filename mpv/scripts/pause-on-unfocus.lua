-- Pausa al perder el foco (toggle). Reanuda al recuperarlo solo si el script fue quien pausó.
local enabled = false        -- estado inicial: activado
local paused_by_us = false

mp.observe_property("focused", "bool", function(_, focused)
    if focused == nil then return end
    if not focused then
        if enabled and not mp.get_property_bool("pause") then
            mp.set_property_bool("pause", true)
            paused_by_us = true
        end
    else
        if paused_by_us then
            mp.set_property_bool("pause", false)
            paused_by_us = false
        end
    end
end)

mp.add_key_binding(nil, "toggle-pause-on-unfocus", function()
    enabled = not enabled
    if not enabled then paused_by_us = false end
    mp.osd_message("Pausar al perder foco: " .. (enabled and "ON" or "OFF"))
end)
