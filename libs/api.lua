json = require "cjson"
constants = require "libs.constants"

local api = {}

function api.getGeminiResponse(prompt, onSuccess, onTokensDetails, onError)
    local url = constants.GEMINI_API_LINK .. "/" ..
        constants.GEMINI_API_VERSION .. "/" ..
        constants.GEMINI_API_MODEL .. ":generateContent"

    local headers = constants.GEMINI_API_HEADERS()
    local payload = constants.GEMINI_API_PAYLOAD(prompt)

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
                "\nResponse: " .. tostring(response)
            )
            return
        end

        local success, result = pcall(json.decode, response)

        if not success then
            reportError("Invalid JSON response: " .. tostring(result))
            return
        end

        local candidate = result.candidates
            and result.candidates[1]

        local parts = candidate
            and candidate.content
            and candidate.content.parts

        local text = parts and parts[1] and parts[1].text

        if type(text) ~= "string" or text == "" then
            reportError("Gemini returned no generated text.")
            return
        end

        if type(onSuccess) == "function" then
            onSuccess(text)
        end

        local usage = result.usageMetadata

        if usage and type(onTokensDetails) == "function" then
            onTokensDetails(usage.totalTokenCount)
        end
    end)
end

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