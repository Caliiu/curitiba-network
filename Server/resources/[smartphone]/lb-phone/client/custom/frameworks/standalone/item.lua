if Config.Framework ~= "standalone" then
    return
end

---@param itemName string
---@return boolean
function HasItem(itemName)

    if vSERVER.CheckItem() then
        return true
    else
        return false
    end
    
end
