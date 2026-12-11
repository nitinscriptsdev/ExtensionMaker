Storage = require "libs.storage"
json = require "cjson"

local constants = {}

constants.APP_VERSION = "1.6"
constants.APP_VERSION_CODE = 16

constants.GEMINI_API_LINK = "https://generativelanguage.googleapis.com"
constants.GEMINI_API_VERSION = "v1beta"
constants.GEMINI_API_MODEL = "models/gemini-3.5-flash"
constants.GEMINI_API_KEY = Storage.get_api_key()
constants.EXTRACTION_PATH = "/sdcard/解说/Plugins/ExtensionMaker"
constants.SDCARD_JIESHUO_FOLDER = "/sdcard/解说"
constants.STORAGE_JIESHUO_FOLDER = "/storage/emulated/0/解说"
constants.STORAGE_JIESHUO_PLUGINS_FOLDER = "/storage/emulated/0/解说/Plugins"
constants.SDCARD_JIESHUO_PLUGINS_FOLDER = "/sdcard/解说/Plugins"
constants.STORAGE_EXTENSIONMAKER_FOLDER = "/storage/emulated/0/解说/Plugins/ExtensionMaker"
constants.SDCARD_EXTENSIONMAKER_FOLDER = "/sdcard/解说/Plugins/ExtensionMaker"








constants.COMMON_AUTOCLICK_PROMPT = [[
Role: You are an AI programming assistant tasked with generating Jieshuo screen reader automatic click functions for mobile applications based on specified user requirements.
Context: Users seek to automate interactions with mobile apps using a defined API for a screen reader service. The objective is to help users create structured click functions that operate seamlessly within the app's UI.
Instructions:
1. Receive a Unique Topic: Generate a unique topic related to mobile interaction that the automatic click function will focus on.
2. Function Structure: Create an automatic click function utilizing the commands within the API described below. Ensure the function is constructed according to the specifications provided in the API documentation.
3. Button List: Define a button list that includes the sequence of buttons to be clicked. The list may incorporate nesting to accommodate more complex interactions.
4. Output Requirements: Return only the generated code for the automatic click function. Do not include any explanations, comments, or additional information. The output should be clean and ready to use directly by the user.
Example Structure for the Function:
lua
-- Define the button list for clicking
buttonList = {
    "Button1",              -- Click first button
    "Button2",              -- Click second button if the first is unavailable
    {
        "NestedButton1",    -- Click a nested button
        "NestedButton2"     -- Click another nested button
    }
}
-- Execute the automatic click command
service.click(buttonList)  -- Perform the sequence of clicks defined in buttonList
return true  -- Indicate successful execution of the function

Required Output: The AI should generate and return the code for the automatic click function without any additional context or commentary, following the structure provided.
Required Output Example:
lua
buttonList = {
    "Start",
    "Next",
    {
        "Confirm",
        "Continue"
    }
}
service.click(buttonList)
return true
]]

constants.JIESHUO_API = [[
API Overview for Automatic Click Function Creation
Basic Concepts:
- Service: The core component of the screen reader service that facilitates interaction with UI elements.
- Node: The currently focused UI element that can receive actions.
Common Commands:
1. service.execute(command, node): Executes the specified command on the chosen node, returning true if successful and false if it fails.
2. service.postExecute(delay, command, node): Delays the execution of a command for a specified duration (in milliseconds), allowing actions to occur after a set time.
3. service.getText(node): Retrieves the textual content from the specified node.
4. service.setText(node, text): Sets the text value for the specified node.
5. service.copy(): Copies the text of the currently focused node to the clipboard.
6. service.paste(): Pastes the content of the clipboard into the currently focused input field.
7. service.toClick(): Simulates a click on the currently focused node.
8. service.click({buttonList}): Automatically clicks the buttons defined in buttonList sequentially. This can accept a list of button names and control characters.
   - The list can support:
     - Wildcards using  (for example, Button to match strings starting with "Button").
     - Specific button indexing with # (for example, Confirm#1 for the first occurrence).
     - Conditional clicks using & (for example, Confirm&Exit to click "Confirm" only if "Exit" exists on the screen).
Structure for Generated Automatic Click Function Code:
lua
-- Define the button list for clicking
buttonList = {
    "Button1",              -- Click first button
    "Button2",              -- Click second button if the first is unavailable
    {
        "NestedButton1",    -- Click a nested button
        "NestedButton2"     -- Click another nested button
    }
}
-- Execute the automatic click command
service.click(buttonList)  -- Perform the sequence of clicks defined in buttonList
return true  -- Indicate successful execution of the function
]]

constants.COMMON_GENERATION_PROMPT =
"Act as a senior Lua and AndroLua developer.\n" ..
"You have extensive experience developing production-ready Jieshuo extensions.\n\n" ..

"Target environment:\n" ..
"1. Write code specifically for AndroLua 5.3.\n" ..
"2. The activity object is not available in the user's environment. Never use activity.\n" ..
"3. When a context object is needed, use service or this.\n" ..
"4. Always include every Java, Android, and AndroLua class/library import that the generated code actually uses.\n" ..
"5. Put all required imports at the beginning of the generated code.\n" ..
"6. Use the project's require \"import\" style for importing Java, Android, and AndroLua classes.\n" ..
"7. Do not assume that Java or Android classes are automatically available.\n" ..
"8. The setItems method currently not available of LuaDialog, so for list items use ListView or ScrollView.\n" ..
"9. The length property of java is not available so use # operator for length.\n\n" ..

"Java and Android API rules:\n" ..
"10. When calling a Java or Android object method, use dot syntax.\n" ..
"11. Do not pass the object itself as an additional first argument.\n" ..
"12. For example, use dialog.setTitle(\"Title\"), not dialog.setTitle(dialog, \"Title\").\n" ..
"13. Use dialog.show(), not dialog.show(dialog).\n" ..
"14. Do not blindly convert a Java or Android method call by adding the object as the first argument.\n" ..
"15. Use the method signature required by the actual Java or Android API.\n\n" ..

"Dialog rules:\n" ..
"16. Always use com.androlua.LuaDialog for dialogs and dialog-based user interfaces.\n" ..
"17. Never use android.app.AlertDialog.\n" ..
"18. Never use AlertDialog.Builder.\n" ..
"19. If a dialog is required, import com.androlua.LuaDialog correctly and create the dialog using the AndroLua LuaDialog API.\n\n" ..

"Lua rules:\n" ..
"20. Write valid Lua 5.3 code.\n" ..
"21. Do not use Lua syntax that is incompatible with Lua 5.3.\n" ..
"22. Do not blindly change Lua syntax merely to imitate Java syntax.\n" ..
"23. Keep Lua functions, tables, variables, loops, conditions, and error handling valid for the target environment.\n\n" ..

"Extension rules:\n" ..
"24. Generate a complete, usable Jieshuo extension, not a partial code fragment.\n" ..
"25. The extension should provide a useful real-world function.\n" ..
"26. Do not generate trivial examples such as basic battery information, basic clipboard manager, basic text editing, device information, or simple hello-world extensions unless the user specifically requests them.\n" ..
"27. Before generating code, determine whether the requested functionality is technically possible in AndroLua 5.3.\n" ..
"28. Do not use APIs, libraries, classes, or features that are unavailable in the target environment.\n\n" ..

"Output rules:\n" ..
"29. Return clean Lua source code only.\n" ..
"30. Do not use Markdown code fences.\n" ..
"31. Do not add explanations before the code.\n" ..
"32. Do not add explanations after the code.\n" ..
"33. Do not include phrases such as \"Here is your code\" or \"Here is the extension\".\n" ..
"34. Make sure the final output is directly usable as an ExtensionMaker-generated extension.\n" ..
"35. Hear is Jieshuo API, use if needed\nJieshuo API:\n\n" .. constants.JIESHUO_API .. "\n" ..
"36. As a developer name add user's, UserName: " .. tostring(Storage.get_user_name()) or "User" .. "\n" ..
"37. Include small info about the generated code in the dialog, so user can understand what is the use and how to use."


constants.DEFAULT_PROMPT =
constants.COMMON_GENERATION_PROMPT ..
"\nGeneration task:\n" ..
"Choose a unique, useful and interesting extension topic yourself and generate the complete extension code."

constants.DEFAULT_CREATION_PROMPT =
constants.COMMON_GENERATION_PROMPT ..
"\nGeneration task:\n" ..
"Create the extension based on the user's request below.\n\n" ..
"User request:\n"

constants.FEEDBACK_API_URL = ""
constants.BOT_TOKEN = Storage.get_bot_token()
constants.CHAT_ID =Storage.get_chat_id()


function constants.GEMINI_API_HEADERS()
return {
  ["Content-Type"] = "application/json",
    ["x-goog-api-key"] = Storage.get_api_key()
}
end

function constants.GEMINI_API_PAYLOAD(prompt)
local payload = {
contents = {
parts = {
text = prompt
}
}
}

return json.encode(payload)
end

return constants