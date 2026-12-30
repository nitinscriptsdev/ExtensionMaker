Import = require "import"
Toast = Import("android.widget.Toast")
Context = Import("android.content.Context")
Intent = Import("android.content.Intent")
ClipData = Import("android.content.ClipData")
Uri = Import("android.net.Uri")
Http = Import("com.androlua.Http")
LuaDialog = Import("com.androlua.LuaDialog")
LinearLayout = Import("android.widget.LinearLayout")
TextView = Import("android.widget.TextView")
Button = Import("android.widget.Button")
CheckBox = Import("android.widget.CheckBox")
ScrollView = Import("android.widget.ScrollView")
EditText = Import("android.widget.EditText")
Constants = require "libs.constants"
Build = Import("android.os.Build")
Storage = require "libs.storage"
Api = require "libs.api"
JSON = require "cjson"

local app = {}



function app.copyToClipboard(text)
local clipboard = this.getSystemService(Context.CLIPBOARD_SERVICE)
local clip = ClipData.newPlainText("Text_Copyed", text)
clipboard.setPrimaryClip(clip)
Toast.makeText(this, "Code copy to clipboard", Toast.LENGTH_SHORT).show()
end

function app.showSettingsScreen()
local userName = Storage.get_user_name() or Storage.get_developer_name() or "Unknown"
local role = Storage.get_app_role() or "Unknown"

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
id="settingsOptionsList",
orientation="vertical",
layout_width="fill",

{
TextView,
id="userNameTV",
text= string.format("%s: %s", role, userName),
layout_width="fill",
},

{
Button,
id="editProfileBTN",
text=string.format("Edit %s profile", role),
layout_width="fill",
},

{
CheckBox,
id="autoRunCB",
text="AutoRun Mode",
checked=Storage.get_auto_run() or false,
layout_width="fill",
},

{
CheckBox,
id="checkUpdateCB",
text="Automatically Check for Updates to ExtensionMaker",
checked=Storage.get_check_update(),
layout_width="fill",
},

{
CheckBox,
id="automaticProjectNamingCB",
text="Automatic project naming (Save does not ask for a name)",
checked=Storage.getAutomaticProjectNaming(),
layout_width="fill",
},

{
Button,
id="extensionMakerDetailsBTN",
text="ExtensionMaker Details",
layout_width="fill",
layout_height="wrap",
enabled=true,
},


{
TextView,
text="Contact With Us",
layout_width="fill",
layout_height="wrap",
},

{
Button,
id="joinWhatsAppGroupBTN",
text="Join WhatsApp Group",
layout_width="fill",
layout_height="wrap",
},

{
Button,
id="joinTelegramChannelBTN",
text="Join Telegram Channel",
layout_width="fill",
layout_height="wrap",
},

{
Button,
id="subscribeYoutubeChannelBTN",
text="Subscribe YouTube Channel",
layout_width="fill",
layout_height="wrap",
},

{
TextView,
text="Data Options",
layout_width="fill",
layout_height="wrap",
},

{
Button,
id="clearAllBTN",
text="Delete All Data",
layout_width="fill",
},

},
},
}

local setting_dialog = LuaDialog()
setting_dialog.setTitle("ExtensionMaker Settings")
setting_dialog.setView(loadlayout(layout))
setting_dialog.setButton("Close", nil)
setting_dialog.show()

editProfileBTN.onClick=function()
if role == "User" then
Account.setupUserProfile()
elseif role == "Developer" then
Account.setupDeveloperProfile()
end
end

autoRunCB.onClick = function()
if autoRunCB.isChecked() then
Storage.save_auto_run(true)
else
Storage.save_auto_run(false)
end
end

checkUpdateCB.onClick=function()
if checkUpdateCB.isChecked() then
Storage.save_check_update(true)
else
Storage.save_check_update(false)
end
end

automaticProjectNamingCB.onClick = function()
if automaticProjectNamingCB.isChecked() then
Storage.setAutomaticProjectNaming(true)
else
Storage.setAutomaticProjectNaming(false)
end
end

clearAllBTN.onClick = function()
app.createDialog({
title="Delete",
message="Are you sure, you want to delete all data?",
positiveButtonText="Yes",
positiveButtonFunction=function()
Storage.clearAll()
Toast.makeText(this, "Data deleted successfully", Toast.LENGTH_SHORT).show()
end,
negativeButtonText="No",
negativeButtonFunction=function()

end
})
end

-- listener of joinWhatsAppGroupBTN button
joinWhatsAppGroupBTN.onClick = function()
-- First Hide Dialog
setting_dialog.hide()
-- Then Hide Main Dialog
dialog.hide()
local link = "https://chat.whatsapp.com/EBtYCDqVqOe1lwrDgf0vej?s=cl&p=a&iam=2"
app.openURL(link, function(err)
app.dialog("Find Error", err)
end)
end

joinTelegramChannelBTN.onClick = function()
-- First Hide Dialog
setting_dialog.hide()
-- Then Hide Main Dialog
dialog.hide()

local link = "https://t.me/jieshuoresources"
app.openURL(link, function(err)
app.dialog("Find Error", err)
end)
end

subscribeYoutubeChannelBTN.onClick = function()
-- First Hide Dialog
setting_dialog.hide()
-- Then Hide Main Dialog
dialog.hide()

local link = "https://youtube.com/@accessibletechguide?si=tOd3vFSV_wiRH_fI"
app.openURL(link, function(err)
app.dialog("Find Error", err)
end)
end

extensionMakerDetailsBTN.onClick = function()
local details = io.open(Constants.SDCARD_EXTENSIONMAKER_FOLDER.."/version.json", "r")
local read_data = details:read("a*")
local content = JSON.decode(read_data)
details.close()

app.dialog("ExtensionMaker Details", string.format("ApplicationName: %s\nVersion: %s\nWhat's New: %s\nCreated by: %s", content.appname, content.version, content.notes, content.developer))
end


end

function app.createDialog(...)
local layout = ...

local dialog = LuaDialog()
dialog.setTitle(layout.title or "")
dialog.setMessage(layout.message or "")
dialog.setPositiveButton(layout.positiveButtonText or "", layout.positiveButtonFunction or nil)
dialog.setNegativeButton(layout.negativeButtonText or "", layout.negativeButtonFunction or nil)
dialog.show()
end

function app.getCorrectString(str)
if type(str) ~= "string" then return "" end

return str:gsub("[%[%]']", " ")
end

function app.show_role_selection(onSelected)
local dialog = LuaDialog()
dialog.setTitle("ExtensionMaker Setup")
dialog.setMessage("Who are you?")

dialog.setButton("User", function()
onSelected("User")
dialog.hide()
end)

dialog.setButton2("Developer", function()
onSelected("Developer")
dialog.hide()
end)

dialog.show()
end

function app.dialog(title, message)
local luaDialog = LuaDialog()
luaDialog.setTitle(title)
luaDialog.setMessage(tostring(message))
luaDialog.setButton("OK", nil)
luaDialog.show()
end

function app.openURL(URL, onError)
local url = Uri.parse(URL)
local ok, err = pcall(function()
local intent = Intent(Intent.ACTION_VIEW, url)
this.startActivity(intent)
end)

if not ok then
onError("Error: "..tostring(err))
end
end

 function app.getTemplates(onComplete)
local file = io.open(Constants.SDCARD_EXTENSIONMAKER_FOLDER.."/assets/templates.json", "r")
if file then
local readAll = file:read("a*")
file:close()
onComplete(true, JSON.decode(readAll))
else
onComplete(false, "Null")
end
end

return app