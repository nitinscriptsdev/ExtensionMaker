Constants = require "libs.constants"
local json = require "cjson"

storage = {}

local PREF_NAME = "EXTENSIONMAKER"
local PROVIDER = "SELECTED_PROVIDER"
local USER_NAME = "USER_NAME"
local API_KEY = "API_KEY"
local MODEL="SELECTED_MODEL"
local BOT_TOKEN = "Bot_Token"
local CHAT_ID = "Chat_Id"
local DEVELOPER_NAME = "Developer_Name"
local PASSWORD = "Developer_Password"
local APP_ROLE = "APP_ROLE"
local AUTO_RUN = "AUTO_RUN"
local CHECK_UPDATE = "CHECK_UPDATE"
local AUTOMATIC_PROJECT_NAMING = "AUTOMATIC_PROJECT_NAMING"
local preferences = this.getSharedPreferences(PREF_NAME, 0)

function storage.setSelectedProvider(provider)
local p = Constants.PROVIDERS[tostring(provider)]
if p ~= nil then
preferences.edit().putString(PROVIDER, json.encode(p)).apply()
end
end

function storage.getSelectedProvider()
local p = preferences.getString(PROVIDER, "{}")
return json.decode(p)
end

function storage.hasSelectedProvider()
local provider = storage.getSelectedProvider()
return provider ~= nil and provider ~= "{}"
end


function storage.setSelectedModel(model)
preferences.edit().putString(MODEL, model).apply()
end

function storage.getSelectedModel()
return preferences.getString(MODEL, nil)
end

function storage.hasSelectedModel()
local model = storage.getSelectedModel()
return model~=nil and model~=""
end

function storage.setAutomaticProjectNaming(state)
preferences.edit().putBoolean(AUTOMATIC_PROJECT_NAMING, state).apply()
end

function storage.getAutomaticProjectNaming()
return preferences.getBoolean(AUTOMATIC_PROJECT_NAMING, false)
end

function storage.useAutomaticProjectNaming()
local state = storage.getAutomaticProjectNaming()
return state~=nil and state~=""
end


function storage.save_check_update(state)
preferences.edit().putBoolean(CHECK_UPDATE, state).apply()
end

function storage.get_check_update()
return preferences.getBoolean(CHECK_UPDATE, false)
end

function storage.has_check_update()
local state = storage.get_auto_run()
return state ~= nil and state ~= ""
end

function storage.save_auto_run(state)
preferences.edit().putBoolean(AUTO_RUN, state).apply()
end

function storage.get_auto_run()
return preferences.getBoolean(AUTO_RUN, false)
end

function storage.has_auto_run()
local state = storage.get_auto_run()
return state ~= nil and state ~= ""
end

function storage.save_app_role(role)
preferences.edit().putString(APP_ROLE, role).apply()
end

function storage.get_app_role()
return preferences.getString(APP_ROLE, nil)
end

function storage.has_app_role()
local role = storage.get_app_role()
return role ~= nil and role ~= ""
end

function storage.has_developer_config()
    local developer_name = storage.get_developer_name()
    local password = storage.get_password()
    local bot_token = storage.get_bot_token()
    local chat_id = storage.get_chat_id()

    return developer_name ~= nil
        and developer_name ~= ""
        and password ~= nil
        and password ~= ""
        and bot_token ~= nil
        and bot_token ~= ""
        and chat_id ~= nil
        and chat_id ~= ""
end

function storage.save_password(password)
    preferences.edit().putString(PASSWORD, password).apply()
end

function storage.get_password()
    return preferences.getString(PASSWORD, nil)
end

function storage.has_password()
local password = storage.get_password()
return password ~= nil and password ~= ""
end

function storage.save_developer_name(name)
    preferences.edit().putString(DEVELOPER_NAME, name).apply()
end

function storage.get_developer_name()
    return preferences.getString(DEVELOPER_NAME, nil)
end

function storage.has_developer_name()
local name = storage.get_developer_name()
return name ~= nil and name ~= ""
end

function storage.save_bot_token(bot_token)
    preferences.edit().putString(BOT_TOKEN, bot_token).apply()
end

function storage.get_bot_token()
    return preferences.getString(BOT_TOKEN, nil)
end

function storage.has_bot_token()
local token = storage.get_bot_token()
return token ~= nil and token ~= ""
end

function storage.save_chat_id(chat_id)
    preferences.edit().putString(CHAT_ID, chat_id).apply()
end

function storage.get_chat_id()
    return preferences.getString(CHAT_ID, nil)
end

function storage.has_chat_id()
local id = storage.get_chat_id()
return id ~= nil and id ~= ""
end

function storage.save_user_name(user_name)
preferences.edit().putString(USER_NAME, user_name).apply()
end

function storage.get_user_name()
return preferences.getString(USER_NAME, nil)
end

function storage.has_user_name()
local user_name = storage.get_user_name()
return user_name ~= nil and user_name ~= ""
end

function storage.save_api_key(api_key)
preferences.edit().putString(API_KEY, api_key).apply()
end

function storage.get_api_key()
return preferences.getString(API_KEY, nil)
end

function storage.has_api_key()
local api_key = storage.get_api_key()
return api_key ~= nil and api_key ~= ""
end

function storage.has_user_config()
local name = storage.get_user_name()
local apikey = storage.get_api_key()
return name ~= nil and name ~= "" and apikey ~= nil and apikey ~= ""
end

function storage.removeKey(key)
preferences.edit().remove(key).apply()
end

function storage.clearAll()
preferences.edit().clear().apply()
end

return storage