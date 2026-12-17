import=require "import"
FileWriter=Import("java.io.FileWriter")
File=Import("java.io.File")
LuaDialog=Import("com.androlua.LuaDialog")
EditText=Import("android.widget.EditText")
LinearLayout = Import("android.widget.LinearLayout")
App=require "libs.app"
Constants=require "libs.constants"

local Save = {}

function Save.saveProject(code, onSuccess, onError)
local layout = {
LinearLayout,
orientation="vertical",

{
EditText,
id="projectNameET",
hint="Enter Project Name",
},
}

local dialog=LuaDialog()
dialog.setTitle("Save Project")
dialog.setView(loadlayout(layout))
dialog.setPositiveButton("Save", function()
local name = tostring(projectNameET.text)

if name == nil or name == "" then
onError("Enter Project Name")
return
end

local success, err = Save.saveThis(name, code)

if success then
onSuccess("Project Saved Successfully")
dialog.hide()
else
onError("Error: "..tostring(err))
end

end)
dialog.setNegativeButton("Cancel", nil)
dialog.show()
end

function Save.getPath(name)
return Constants.STORAGE_JIESHUO_PLUGINS_FOLDER.."/"..tostring(name)
end

function Save.saveThis(name, code)
local path=Save.getPath(name)
local file=File(path)
if not file.exists() then
local s = file.mkdirs()

if s then
local success = Save.createProjectFiles(path, code)

if success then
return true, "Project Save Successfully!"
end
end
end
end

function Save.createProjectFiles(rootPath, code)
local file = File(rootPath.."/main.lua")

if not file.exists() then
 file.createNewFile()
if file then
local writer = FileWriter(file)
writer.write(tostring(code))
writer.flush()
writer.close()
return true
end
end
end


return Save
