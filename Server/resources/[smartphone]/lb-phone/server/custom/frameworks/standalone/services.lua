if Config.Framework ~= "standalone" then
    return
end

---@param source number
---@return string
function GetJob(source)
    local Passport = vRP.Passport(source)
    
    if Passport then
        local job = vRP.GetUserType(Passport,"Work")
        print("^3[LB-PHONE DEBUG] GetJob - Source:", source, "Passport:", Passport, "Job:", job, "^0")
        return job
    end
    
    print("^1[LB-PHONE DEBUG] GetJob - Source:", source, "sem Passport^0")
    return nil
end

---Get all players with a specific job (including offline players)
---@param job string
---@return { firstname: string, lastname: string, grade: string, number: string }[] employees
function GetAllEmployees(job)
    local employees = {}
    local hierarchy = vRP.Hierarchy(job)
    local groupData = vRP.GetSrvData("Permissions:"..job)

    if not groupData or type(groupData) ~= "table" then return employees end

    for passport, level in pairs(groupData) do
        local identity = vRP.Identity(passport)

        local phoneNumber = "000-000"
        -- Converter passport para string
        local Consult = vRP.Query("smartphone/Phone",{ Passport = tostring(passport) })
		if Consult[1] and Consult[1]["phone_number"] then
			phoneNumber = exports["lb-phone"]:FormatNumber(Consult[1]["phone_number"])
		end

        if identity then
            table.insert(employees, {
                firstname = identity.name,
                lastname = identity.name2,
                grade = hierarchy[level],
                number = phoneNumber
            })
        end
    end

    return employees
end

---Get all online players with a specific job
---@param job string
---@return number[] # An array of sources with this job
function GetEmployees(job)
    print("^3[LB-PHONE DEBUG] GetEmployees chamado para job: " .. tostring(job) .. "^0")
    
    local employees = {}
    local Service, Total = vRP.NumPermission(job)
    
    print("^3[LB-PHONE DEBUG] Total em serviço: " .. tostring(Total) .. "^0")
    
    if Total > 0 then 
        for Passport, Source in pairs(Service) do 
            print("^3[LB-PHONE DEBUG] Verificando Passport: " .. tostring(Passport) .. " Source: " .. tostring(Source) .. "^0")
            
            if Source and vRP.HasService(tonumber(Passport), job) then
                print("^3[LB-PHONE DEBUG] Adicionando funcionário Source: " .. tostring(Source) .. "^0")
                employees[#employees + 1] = Source
            else
                print("^1[LB-PHONE DEBUG] Funcionário não está em serviço ou Source inválido^0")
            end
        end
    end
    
    print("^2[LB-PHONE DEBUG] Total de funcionários retornados: " .. #employees .. "^0")
    return employees
end

---Refresh all companies and update the open status
function RefreshCompanies()
    for i = 1, #Config.Companies.Services do
        local company = Config.Companies.Services[i]
        local job = company.job

        if type(job) == "string" then
            local _, total = vRP.NumPermission(job)
            company.open = total and total > 0 or false
        else
            company.open = false
        end
    end
end

