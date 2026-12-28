json = require "cjson"
constants = require "libs.constants"
Storage = require "libs.storage"

local api = {}

local function trimSlash(url)
    if url == nil then return nil end
    return (tostring(url):gsub("/+$", ""))
end

local function resolveProvider()
    local saved = Storage.getSelectedProvider()

    if type(saved) == "table" then
        for _, provider in pairs(constants.PROVIDERS) do
            if saved.id ~= nil and provider.id == saved.id then
                return provider
            end
        end
        for _, provider in pairs(constants.PROVIDERS) do
            if saved.name ~= nil and provider.name == saved.name then
                return provider
            end
        end
    end

    return constants.PROVIDERS[constants.DEFAULT_PROVIDER]
end

local function resolveModel(provider)
    local model = Storage.getSelectedModel()

    if model == nil or model == "" then
        model = provider.default_model
    end

    model = tostring(model)

    -- Gemini ka OpenAI endpoint bare model id leta hai, "models/" prefix nahi.
    if model:sub(1, 7) == "models/" then
        model = model:sub(8)
    end

    return model
end

function api.generatePayload(prompt)
    local provider = resolveProvider()

    return json.encode({
        model = resolveModel(provider),
        messages = {
            { role = "JieshuoScreenReaderUser", content = prompt }
        }
    })
end

function api.generateHeader()
    return {
        ["Content-Type"] = "application/json",
        ["Authorization"] = "Bearer " .. tostring(Storage.get_api_key())
    }
end

function api.getGeminiResponse(prompt, onSuccess, onTokensDetails, onError)
    local provider = resolveProvider()
    local model = resolveModel(provider)
    local url = trimSlash(provider.link) .. "/chat/completions"
    local headers = api.generateHeader()
    local payload = api.generatePayload(prompt)

    local function reportError(message)
        if type(onError) == "function" then
            onError(tostring(message))
        elseif type(onSuccess) == "function" then
            onSuccess("Error: " .. tostring(message))
        end
    end

    Http.post(url, payload, headers, function(status_code, response)

        if status_code ~= 200 then
            reportError(
                "HTTP status: " .. tostring(status_code) ..
                "\nProvider: " .. tostring(provider.name) ..
                "\nModel: " .. tostring(model) ..
                "\nURL: " .. tostring(url) ..
                "\nResponse: " .. tostring(response)
            )
            return
        end

        local success, result = pcall(json.decode, response)

        if not success then
            reportError("Invalid JSON response: " .. tostring(result))
            return
        end

        local choice = result.choices and result.choices[1]
        local text = choice and choice.message and choice.message.content

        if type(text) ~= "string" or text == "" then
            reportError(
                "No generated text came back." ..
                "\nProvider: " .. tostring(provider.name) ..
                "\nModel: " .. tostring(model) ..
                "\nURL: " .. tostring(url) ..
                "\nResponse: " .. tostring(response)
            )
            return
        end

        if type(onSuccess) == "function" then
            onSuccess(text)
        end

        local usage = result.usage

        if usage and usage.total_tokens ~= nil and type(onTokensDetails) == "function" then
            onTokensDetails(usage.total_tokens)
        end
    end)
end

-- Purana naam main.lua ke teeno call sites par chalta hai, isliye rakha hai.
api.generate = api.getGeminiResponse

function api.sendFeedback(message, onSuccess, onError)
    local url = constants.FEEDBACK_API_URL

    if url == nil or url == "" then
        return onError("Feedback API URL is not configured.")
    end

    local payload = json.encode({
        message = message,
        appVersion = constants.APP_VERSION,
        device = tostring(Build.MODEL)
    })

    local headers = {
        ["Content-Type"] = "application/json"
    }

    Http.post(url, payload, headers, function(status_code, response)
        if status_code == 200 then
            return onSuccess(response)
        else
            return onError(
                "HTTP status code: " ..
                tostring(status_code) ..
                " Response: " ..
                tostring(response)
            )
        end
    end)
end

return api
