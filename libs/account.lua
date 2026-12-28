Import = require "import"
TextView = Import("android.widget.TextView")
LuaDialog = Import("com.androlua.LuaDialog")
EditText = Import("android.widget.EditText")
View = Import("android.view.View")
Spinner=Import("android.widget.Spinner")
ArrayAdapter=Import("android.widget.ArrayAdapter")
LinearLayout = Import("android.widget.LinearLayout")
Button = Import("android.widget.Button")
ScrollView = Import("android.widget.ScrollView")
Toast = Import("android.widget.Toast")
Storage = require "libs.storage"
account = {}

function account.setupDeveloperProfile()
local layout = {
LinearLayout,
orientation="vertical",
layout_width="fill",
layout_height="fill",

{
ScrollView,
id="scroll",
layout_width="fill",

{
LinearLayout,
orientation="vertical",
layout_width="fill",

{
TextView,
text="Enter Developer Name",
layout_width="fill",
layout_height="wrap",
},

{
EditText,
id="developerName",
hint="Name",
layout_width="fill",
},

{
TextView,
text="Enter Strong Password",
layout_width="fill",
layout_height="wrap",
},

{
EditText,
id="developerPassword",
hint="Password",
layout_width="fill",
},

{
TextView,
text="Enter Telegram Bot Token",
layout_width="fill",
layout_height="fill",
},

{
EditText,
id="developerToken",
hint="Token",
layout_width="fill",
},

{
TextView,
text="Enter Telegram Chat ID",
layout_width="fill",
layout_height="wrap",
},

{
EditText,
id="developerId",
hint="ID",
},
},
},
}

local dialog = LuaDialog()
dialog.setTitle("Setup Developer Profile")
dialog.setView(loadlayout(layout))
dialog.setPositiveButton("Save", function()
local name = developerName.text
local password = developerPassword.text
local token = developerToken.text
local id = developerId.text

if name ~= nil and name ~= "" and password ~= nil and password ~= "" and token ~= nil and token ~= "" and id ~= nil and id ~= "" then
Storage.save_developer_name(name)
Storage.save_password(password)
Storage.save_bot_token(token)
Storage.save_chat_id(id)
Storage.save_app_role("Developer")
dialog.hide()
else
Toast.makeText(this, "Enter complete details", Toast.LENGTH_SHORT).show()
end
end)
dialog.setNegativeButton("Cancel", nil)
dialog.show()
end

function account.add_user_name()
 layout = {
EditText,
id="user_name",
hint = "Enter user name",
gravity = "center",
}

local dlg = LuaDialog()
dlg.setTitle("Add user name")
dlg.setView(loadlayout	(layout))
dlg.setPositiveButton("Save", function()
local username = tostring(user_name.text)

if username ~= nil and username ~= "" then
Storage.save_user_name(username)
dlg.hide()
else
Toast.makeText(activity, "Please, Enter User Name.", Toast.LENGTH_SHORT).show()
end
end)
dlg.show()
end

function account.setupUserProfile()
local providers = Constants.PROVIDER_ORDER
local selectedProviderIs

local layout = {
LinearLayout,
orientation="vertical",
layout_width="fill",
layout_height="fill",

{
ScrollView,
id="scroll",
layout_width="fill",

{
LinearLayout,
orientation=1,
id="userProfileOptionsList",

{
TextView,
id="userNameTV",
text="Enter unique user name",
},

{
EditText,
id="userNameET",
hint="UserName",
},

{
TextView,
text="Which provider do you like to use? choose below",
},

{
Spinner,
id="providerDB",
},

{
TextView,
id="aiModelTV",
text="Which Gemini Model do you like to use? type below",
},

{
EditText,
id="aiModelET",
text=Storage.getSelectedModel(),
hint="Enter Gemini Model",
},

{
TextView,
id="apiKeyTV",
text="Enter Gemini APIKey",
},

{
EditText,
id="api_key",
hint = "APIKey",
},
},
},
}

local dlg = LuaDialog()
dlg.setTitle("Setup User Profile")
dlg.setView(loadlayout(layout))
dlg.setPositiveButton("Save", function()
local name = tostring(userNameET.text)
local provider = selectedProviderIs
local model = tostring(aiModelET.text)
local apikey = tostring(api_key.text)

if name ~= nil and name ~= "" and model ~= nil and model ~= "" and apikey ~= nil and apikey ~= "" then
Storage.save_user_name(name)
Storage.setSelectedModel(model)
Storage.save_api_key(apikey)
Storage.save_app_role("User")
dlg.hide()
else
Toast.makeText(this, "Enter Complete Details", Toast.LENGTH_SHORT).show()
end
end)
dlg.setNegativeButton("Cancel", nil)
dlg.show()

local adapter = ArrayAdapter(this, android.R.layout.simple_spinner_item, providers)
adapter.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item)
providerDB.setAdapter(adapter)

providerDB.onItemSelected=function(parent, view, index, id)
local providername = providers[index+1]
Storage.setSelectedProvider(tostring(providername))
end

end


return account