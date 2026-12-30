Import = require "import"
LinearLayout = Import("android.widget.LinearLayout")
TextView = Import("android.widget.TextView")
Button = Import("android.widget.Button")
Spinner=Import("android.widget.Spinner")
ArrayAdapter=Import("android.widget.ArrayAdapter")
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
Save = require "libs.save"
json=require "cjson"



if Storage.has_check_update() then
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
end

-- Show ExtensionMaker setup screen
 local app_role = Storage.has_app_role()

if not app_role then
App.show_role_selection(function(selected)

if selected == "User" then
Account.setupUserProfile()
elseif selected == "Developer" then
Account.setupDeveloperProfile()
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
Spinner,
id="templatesDB",
    contentDescription="Templates",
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
App.openURL("https://wa.me/message/BCZXZJR62L25D1", function(err)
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

local save = Button()
save.setText("Save")
save.onClick = function()
Save.saveProject(tostring(code.text),
function(saved)
App.dialog("Success Message", saved)
end,
function(err)
App.dialog("Find Error", err)
end)
end


extensionsList.addView(code)
extensionsList.addView(copy)
extensionsList.addView(run)
extensionsList.addView(save)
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
    local prompt = Constants.renderPrompt(Constants.DEFAULT_PROMPT)
    local maxAttempts = 3
    local attempt = 0

    Toast.makeText(this, "Processing start", Toast.LENGTH_LONG).show()

    generationStatus.setText("Generating...")

    createBTN.setEnabled(false)
    generateNew.setEnabled(false)
    generateAutoClick.setEnabled(false)

    local function requestGeneration()

        attempt = attempt + 1

        Api.getGeminiResponse(
            tostring(prompt),

            function(message)

                local code = cleanResponse(message)
                local valid, err = Validator.validate(code)
                local isAutoRunEnabled = Storage.get_auto_run()

                Toast.makeText(
                    this,
                    "Processing complete",
                    Toast.LENGTH_LONG
                ).show()

                if valid then

                    if isAutoRunEnabled then
                        local success, result = Validator.run(code)
                        if not success then
                            valid = false
                            err = result
                        end
                    end
                end

                if not valid then

                    if attempt < maxAttempts then

                        Toast.makeText(
                            this,
                            "Generating again...",
                            Toast.LENGTH_LONG
                        ).show()

                        requestGeneration()
                        return

                    else
                        generationStatus.setText("")

                        createBTN.setEnabled(true)
                        generateNew.setEnabled(true)
                        generateAutoClick.setEnabled(true)

                        App.dialog(
                            "Generation Failed",
                            "Maximum attempts reached.\n\nError: "
                            .. tostring(err)
                        )

                        return
                    end

                end

                addNew(code)

                generationStatus.setText("")

                createBTN.setEnabled(true)
                generateNew.setEnabled(true)
                generateAutoClick.setEnabled(true)

            end,

            function(tokens)
-- Currently do nothing
            end,

            function(err)
                handleGenerationError(err)
            end
        )

    end

    requestGeneration()
end


function createBTN.onClick()
local user_request = tostring(creationET.text)
local system_prompt = Constants.renderPrompt(Constants.DEFAULT_CREATION_PROMPT)
local prompt = system_prompt .. user_request
local maxAttempts = 3
local attempt = 0

local function requestGeneration()
attempt=attempt+1

-- Toast message
Toast.makeText(this, "Processing start", Toast.LENGTH_LONG).show()

addNew(tostring(user_request))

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

-- Show AI response
if valid then
if isAutoRunEnabled then
local success, result = Validator.run(code)
if not success then
valid=false
err=result
end
end
end

if not valid then
if attempt <= maxAttempts then
requestGeneration()
Toast.makeText(this, "Generating Again...", Toast.LENGTH_LONG).show()
return
end
else

-- Hide generation status
generationStatus.setText("")

-- Enable create and generate new buttons
createBTN.setEnabled(true)
generateNew.setEnabled(true)
generateAutoClick.setEnabled(true)

-- Clear text box
creationET.setText("")

-- Add response
addNew(code)
end
end,
function(tokens)
-- Currently do nothing
end,
function(err)
handleGenerationError(err)
end)
end

requestGeneration()
end

function generateAutoClick.onClick()
local prompt = Constants.COMMON_AUTOCLICK_PROMPT .. "\nJieshuo API\n" .. Constants.JIESHUO_API
local maxAttempts = 3
local attempt = 0

local function requestGeneration()
attempt=attempt+1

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

if valid then
if isAutoRunEnabled then
local success, result = Validator.run(code)
if not success then
valid=false
err=result
end
end
end

if not valid then
if attempt <= maxAttempts then
Toast.makeText(this, "Generating again...", Toast.LENGTH_LONG).show()
requestGeneration()
return
end
else


addNew(code)

-- Toast message
Toast.makeText(this, "Processing complete", Toast.LENGTH_LONG).show()

-- Hide generation message
generationStatus.setText("")

-- disable buttons
createBTN.setEnabled(true)
generateNew.setEnabled(true)
generateAutoClick.setEnabled(true)
end
end,
function(tokens)
-- Currently do nothing
end,
function(err)
handleGenerationError(err)
end)
end
requestGeneration()
end

function settingsBTN.onClick()
App.showSettingsScreen()
end

-- Store Templates Hear
local templates={}

App.getTemplates(function(status, data)
    if status and type(data) == "table" then
templates=data
local adapter=ArrayAdapter(this, android.R.layout.simple_spinner_item, templates)
adapter.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item)
templatesDB.setAdapter(adapter)
else
table.insert(templates,data)
end
end)

templatesDB.onItemSelected=function(parent, view, index, id)
local position=index+1
local templat=templates[position]
creationET.setText(tostring(templat))
Toast.makeText(this, templat, Toast.LENGTH_SHORT).show()
end



