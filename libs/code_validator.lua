local validator = {}

function validator.run(code)
if type(code) ~= "string" or code == "" then
return false, "Code is empty."
end

local fn, err = load(code)

if not fn then
return false, tostring(err)
end
local success, result = pcall(fn)

if not success then
return false, tostring(result)
end

return true, result
end

function validator.validate(code)
    if type(code) ~= "string" or code == "" then
        return false, "Generated code is empty."
    end

    local fn, err = load(code)

    if not fn then
        return false, "Lua syntax error:\n" .. tostring(err)
    end

    return true, nil
end

return validator