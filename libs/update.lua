Import = require "import"
Environment = Import("android.os.Environment")
Intent = Import("android.content.Intent")
File = Import("java.io.File")
MimeTypeMap = Import("android.webkit.MimeTypeMap")
ZipUtil = Import("com.androlua.ZipUtil")

local Update = {}

local constants = require "libs.constants"
local json = require "cjson"

 function Update.getLocalVersion()
    return {
        version = constants.APP_VERSION,
        versionCode = constants.APP_VERSION_CODE
    }
end

 function Update.checkRemoteVersion(url, onSuccess, onError)

    Http.get(url, nil, nil, function(status_code, response)

        if status_code == 200 then

            local ok, data = pcall(json.decode, response)

            if ok and data then
    if onSuccess then
                onSuccess(data)
end
            else
                if onError then
                    onError("Invalid version.json")
                end
            end

        else

            if onError then
                onError("HTTP status code: " .. tostring(status_code))
            end

        end

    end)

end

 function Update.isUpdateAvailable(remoteData)
if not Update.validateRemoteData(remoteData) then
return false
end

    local localVersion = Update.getLocalVersion()

    return remoteData.versionCode > localVersion.versionCode
end

 function Update.validateRemoteData(data)
if type(data) ~= "table" then
return false
end

if type(data.version) ~= "string" then
return false
end

if type(data.versionCode) ~= "number" then
return false
end

if type(data.downloadUrl) ~= "string" then
return false
end

if type(data.notes) ~= "string" then
return false
end

return true
end

function Update.checkForUpdate(url, onSuccess, onError)
    Update.checkRemoteVersion(
url,
function(remoteData)
if not Update.validateRemoteData(remoteData) then
if onError then
onError("Invalid remote update data")
end
return
end

if onSuccess then
    if Update.isUpdateAvailable(remoteData) then
onSuccess(remoteData)
else
onSuccess(nil)
end
end
end,
function(Error)
if onError then
onError(Error)
end
end)
end

function Update.downloadPackage(url, path, onSuccess, onError)
    Http.download(url, path, function(status_code, response)
        if status_code == 200 then
            local file = io.open(path, "r")

            if file then
                file:close()

                if onSuccess then
                    onSuccess(path)
                end
            else
                if onError then
                    onError("Download completed, but the file was not found.")
                end
            end
        else
            if onError then
                onError(
                    "Download failed. HTTP status code: "
                    .. tostring(status_code)
                    .. " Response: "
                    .. tostring(response)
                )
            end
        end
    end)
end

function Update.getDownloadPath()
    local downloadDir = Environment.getExternalStoragePublicDirectory(
        Environment.DIRECTORY_DOWNLOADS
    )

    return tostring(downloadDir) .. "/ExtensionMaker.ppk"
end

function Update.deleteCurrent()
local folder = File(Constants.STORAGE_EXTENSIONMAKER_FOLDER)
if folder.exists() then
folder.delete()
end
end

-- Extract ZIP file
function Update.installUpdate(path, onSuccess, onError)
Update.deleteCurrent()    -- Delete first
local file = File(path)
if not file.exists() then
return onError("ExtensionMaker Error: File Not Found")
end

local output = tostring(constants.EXTRACTION_PATH) 
local success = ZipUtil.unzip(path, output)

if success then
onSuccess("Extracted Successfully!")
else
onError("Extraction Failed.")
end

end


function Update.getMimeType(path)
if path == "" or path == nil then
return false, nil
end

local ext = path:match("%.([~%.]+)$") or path:match(".zip$")
if ext then
local mime = MimeTypeMap.getSingleton().getMimeTypeFromExtension(ext:lower())
return true, mime
else
return false, nil
end
end

function Update.shareUpdate(path, onSuccess, onError)
local file = File(path)
if not file.exists() then
onError("Error: File Not Found\nCheck: Download Folder or Try again")
end
local success, mime = Update.getMimeType(path)
if not success then
onError("Error: File Type Not Supported")
end
local uri = this.getUriForFile(file)
local intent = Intent(Intent.ACTION_VIEW)
intent.setDataAndType(uri, mime)
this.startActivity(Intent.createChooser(intent, "Import ExtensionMaker From"))
end

return Update