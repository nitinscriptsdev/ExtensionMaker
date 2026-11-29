local validator = {}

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