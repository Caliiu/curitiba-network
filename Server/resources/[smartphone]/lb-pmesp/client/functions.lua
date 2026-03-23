local APP_IDENTIFIER = "pmesp"

---@param action string
---@param data any
function SendAppMessage(action, data)
    exports["lb-phone"]:SendCustomAppMessage(APP_IDENTIFIER, {
        action = action,
        data = data
    })
end
