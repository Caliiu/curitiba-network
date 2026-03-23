-- Exports de compatibilidade com vRP
-- Permite que outros recursos consultem o estado do telefone

exports("IsOpen", function()
    return phoneOpen == true
end)
