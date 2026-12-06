Import = require "import"
LinearLayout = Import("android.widget.LinearLayout")
TextView = Import("android.widget.TextView")
Button = Import("android.widget.Button")
ScrollView = Import("android.widget.ScrollView")
Toast = Import("android.widget.Toast")
EditText = Import("android.widget.EditText")
App = require "libs.app"
Account = require "libs.account"
Storage = require "libs.storage"
Api = require "libs.api"
Constants = require "libs.constants"
Update = require "libs.update"
Validator = require "libs.code_validator"


-- Check for update
Update.checkForUpdate(
"https://raw.githubusercontent.com/nitinscriptsdev/ExtensionMaker/main/version.json",
function(updateData)
if updateData then

App.createDialog({
title = "Update Available",
message = "Version " .. updateData.version .. " is available.\n\n" .. updateData.notes,

positiveButtonText = "Update",
positiveButtonFunction = function()

local downloadPath = Update.getDownloadPath()

Update.downloadPackage(
updateData.downloadUrl,
downloadPath,

function(path)

-- First close main dialog
dialog.hide()

-- Show Importent Note
App.dialog("Importent Note", "After the import is complete , please restart your device once!")

-- Open downloaded package for import
Update.installUpdate(downloadPath, 
function(message)
App.dialog("Updated", message)
end,
function(error_message)
App.dialog("Find Error", error_message)
end)
end,

function(errorMessage)
App.dialog(
"Download Failed",
"The update could not be downloaded.\n\nPlease check your internet connection and try again later.\n\nError: "..tostring(errorMessage)
)
end
)

end,

negativeButtonText = "Later",
negativeButtonFunction = function()

-- Speak later message
service.speak("Later")
end
})

end
end,
function(errorMessage)
-- Ignore update-check errors for now
end
)

-- Show ExtensionMaker setup screen
 local app_role = Storage.has_app_role()

if not app_role then
App.show_role_selection(function(selected)

if selected == "User" then
Account.setupUserProfile()
elseif selected == "Developer" then
Account.add_developer_profile()
end
end)
return
end

local layout = {
LinearLayout,
orientation="vertical",
layout_width="fill",
layout_height="fill",

{
ScrollView,
id="topScroll",
layout_width="fill",

{
LinearLayout,
orientation="vertical",

{
EditText,
id="creationET",
hint="What do you want to get created? ",
},

{
Button,
id="createBTN",
text="Create",
layout_width="fill",
},

{
Button,
id="generateNew",
text="Generate New",
layout_width="fill",
layout_height="wrap",
},

{
Button,
id="generateAutoClick",
text="Generate AutoClick",
layout_width="fill",
layout_height="wrap",
},

{
Button,
id="feedbackBTN",
text="Send Feedback or Suggestions",
layout_width="fill",
layout_height="wrap",
},

{
Button,
id="settingsBTN",
text="Settings",
layout_width="fill",
layout_height="wrap",
},
},
},

{
ScrollView,
id="scroll",
layout_width="fill",
layout_height=0,
layout_weight=1,

{
LinearLayout,
id="extensionsList",
orientation="vertical",

{
TextView,
id="generationStatus",
text="",
layout_width="fill",
layout_height="wrap",
},

},
},
}


 dialog = LuaDialog()
dialog.setTitle("ExtensionMaker")
dialog.setView(loadlayout(layout))
dialog.setNegativeButton("Close", nil)
dialog.show()

function feedbackBTN.onClick()
App.sendFeedback(function(err)
if err then
App.dialog("Error", err)
end
end)
dialog.dismiss()
end

function addNew(new)
local code= TextView()
code.setText(tostring(new))

local copy = Button()
copy.setText("Copy")
copy.onClick = function()
local text = tostring(code.text)
App.copyToClipboard(text)
end

local run = Button()
run.setText("Run")
run.onClick = function()
Validator.run(tostring(code.text))
end

extensionsList.addView(code)
extensionsList.addView(copy)
extensionsList.addView(run)
end

local function handleGenerationError(message)
    generationStatus.setText("")

    createBTN.setEnabled(true)
    generateNew.setEnabled(true)
    generateAutoClick.setEnabled(true)

    App.dialog("Gemini API Error", tostring(message))
end


function cleanResponse(response)
if type(response) ~= "string" then
return ""
end

response = response:gsub("^%s*```%w*%s*", "")
response = response:gsub("%s*```%s*$", "")

return response
end

function generateNew.onClick()
local prompt = Constants.DEFAULT_PROMPT

-- Toast message
Toast.makeText(this, "Processing start", Toast.LENGTH_LONG).show()

-- Show generation message
generationStatus.setText("Generating...")

-- Disable create and generate new buttons
createBTN.setEnabled(false)
generateNew.setEnabled(false)
generateAutoClick.setEnabled(false)

-- Send request to AI
Api.getGeminiResponse(tostring(prompt), function(message)
local code = cleanResponse(message)
local valid, err = Validator.validate(code)
local isAutoRunEnabled = Storage.get_auto_run()


-- Toast message
Toast.makeText(this,"Processing complete", Toast.LENGTH_LONG).show()

-- Add AI response
if valid then
addNew(code)

-- Run automatic
if isAutoRunEnabled then
local success, result = Validator.run(code)

if not success then
App.dialog("Execution Error", result)
end

end
else
App.dialog("Find error", tostring(err))
end

-- Hide generation status
generationStatus.setText("")

-- Enable create and generate new buttons
createBTN.setEnabled(true)
generateNew.setEnabled(true)
generateAutoClick.setEnabled(true)
end,
function(message)

-- Add tokens details
addNew(message)
end,
function(err)
handleGenerationError(err)
end)
end

function createBTN.onClick()
local user_request = tostring(creationET.text)
local system_prompt = Constants.DEFAULT_CREATION_PROMPT
local prompt = system_prompt .. user_request

-- Toast message
Toast.makeText(this, "Processing start", Toast.LENGTH_LONG).show()

-- Show generation message
generationStatus.setText("Generating...")

-- Disable create and generate new buttons
createBTN.setEnabled(false)
generateNew.setEnabled(false)
generateAutoClick.setEnabled(false)

-- Send response to AI
Api.getGeminiResponse(tostring(prompt), function(message)
local code = cleanResponse(message)
local valid, err = Validator.validate(code)
local isAutoRunEnabled = Storage.get_auto_run()


-- Toast message
Toast.makeText(this, "Processing complete", Toast.LENGTH_LONG).show()

-- Show AI response
if valid then
addNew(code)

if isAutoRunEnabled then
local success, result = Validator.run(code)

if not success then
App.dialog("Execution Error", result)
end

end
else
App.dialog("Find error", tostring(err))
end

-- Hide generation status
generationStatus.setText("")

-- Enable create and generate new buttons
createBTN.setEnabled(true)
generateNew.setEnabled(true)
generateAutoClick.setEnabled(true)
end,
function(message)

-- Add tokens details
addNew(message)
end,
function(err)
handleGenerationError(err)
end)

end

function generateAutoClick.onClick()
local prompt = Constants.COMMON_AUTOCLICK_PROMPT .. "\nJieshuo API\n" .. Constants.JIESHUO_API

-- Toast message
Toast.makeText(this, "Processing start", Toast.LENGTH_LONG).show()

-- Show generation message
generationStatus.setText("Generating...")

-- Disable create, generateNew, AutoClick buttons
createBTN.setEnabled(false)
generateNew.setEnabled(false)
generateAutoClick.setEnabled(false)

-- Send request to AI
Api.getGeminiResponse(prompt, function(message)
local code = cleanResponse(message)
local valid, err = Validator.validate(code)
local isAutoRunEnabled = Storage.get_auto_run()

-- Toast message
Toast.makeText(this, "Processing complete", Toast.LENGTH_LONG).show()

-- Hide generation message
generationStatus.setText("")

-- disable buttons
createBTN.setEnabled(true)
generateNew.setEnabled(true)
generateAutoClick.setEnabled(true)

if valid then
addNew(code)
if isAutoRunEnabled then
local success, result = Validator.run(code)

if not success then
App.dialog("Execution Error", result)
end

end
else
App.dialog("Find error", err)
end

end,
function(tokens)
addNew(tokens)
end,
function(err)
handleGenerationError(err)
end)
end

function settingsBTN.onClick()
App.showSettingsScreen()
end

