--[[
    Ketamine UI — key loader

    The library itself isn't published. This loader sends your access key to the
    Ketamine auth server, which returns the library only for a valid key.

    Usage:
        getgenv().KETAMINE_KEY = "KTM-your-key"
        local Ketamine = loadstring(game:HttpGet("https://raw.githubusercontent.com/dnswire/ketamine-ui/main/loader.lua"))()

    Discord-locked keys: the first load opens a verification link (copied to your
    clipboard). Sign in with the Discord account linked to the key and the UI loads.
    After that, a token saved in your executor's folder (ketamine_trust.txt) skips
    the check for 24 hours.

    Only the key (and that token, if you have one) is sent. Nothing about you or
    your game is collected.
--]]

local BASE_URL = "https://ketamine-ui.vercel.app"
local TRUST_FILE = "ketamine_trust.txt"

local HttpService = game:GetService("HttpService")
local env = (typeof(getgenv) == "function" and getgenv()) or _G
local key = env.KETAMINE_KEY

local function fail(message)
	error("[Ketamine] " .. message, 0)
end

local function notify(title, text, duration)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", { Title = title, Text = text, Duration = duration or 8 })
	end)
end

if type(key) ~= "string" or key == "" or key:find("PASTE", 1, true) then
	fail('no access key: set getgenv().KETAMINE_KEY = "KTM-..." before loading')
end

-- POST needs the executor's request function (HttpGet can't send a body)
local httpRequest = (typeof(syn) == "table" and syn.request)
	or (typeof(http) == "table" and http.request)
	or (typeof(http_request) == "function" and http_request)
	or (typeof(request) == "function" and request)
	or (typeof(fluxus) == "table" and fluxus.request)
if typeof(httpRequest) ~= "function" then
	fail("your executor has no request() function, which is needed to check your key")
end

local function post(path, payload)
	local ok, response = pcall(httpRequest, {
		Url = BASE_URL .. path,
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = HttpService:JSONEncode(payload),
	})
	if not ok or type(response) ~= "table" then
		fail("couldn't reach the auth server: " .. tostring(response))
	end
	return tonumber(response.StatusCode) or 0, tostring(response.Body or ""), response.Headers or {}
end

local function header(headers, name)
	for k, v in pairs(headers) do
		if string.lower(tostring(k)) == name then return v end
	end
	return nil
end

-- Saved trust token from an earlier Discord verification (if the executor can store files)
local function readTrust()
	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		local ok, value = pcall(function() return isfile(TRUST_FILE) and readfile(TRUST_FILE) or nil end)
		if ok and type(value) == "string" and #value > 0 then return value end
	end
	return nil
end
local function saveTrust(token)
	if token and typeof(writefile) == "function" then pcall(writefile, TRUST_FILE, token) end
end

local function run(source)
	local chunk, compileErr = loadstring(source)
	if not chunk then fail("the library failed to load: " .. tostring(compileErr)) end
	return chunk()
end

local function check(status, body)
	if status == 401 then fail("invalid key") end
	if status == 403 then
		if body == "key expired" then fail("your key has expired") end
		if body == "key revoked" then fail("your key has been revoked") end
		fail(body) -- e.g. "link your Discord first: <url>"
	end
	if status == 429 then fail("too many attempts, wait a minute and try again") end
end

local status, body = post("/api/load", { key = key, trust = readTrust() })
check(status, body)
if status == 200 then return run(body) end
if status ~= 428 then fail("auth server error (" .. tostring(status) .. "): " .. body) end

-- 428: this key is Discord-locked. Ask the player to verify, then poll.
local info = HttpService:JSONDecode(body)
local url = info.verify_url
local clip = (typeof(setclipboard) == "function" and setclipboard)
	or (typeof(toclipboard) == "function" and toclipboard)
	or (typeof(setrbxclipboard) == "function" and setrbxclipboard)
local copied = clip and pcall(clip, url) or false
print("[Ketamine] Verify with Discord to continue: " .. url)
notify("Ketamine: verify with Discord", copied and "Link copied. Open it in your browser and sign in with Discord." or "Open the link printed in the console (F9) and sign in with Discord.", 15)

local deadline = os.clock() + (tonumber(info.expires_in) or 300)
while os.clock() < deadline do
	task.wait(2)
	local s, b, headers = post("/api/verify", { key = key, code = info.code })
	if s == 200 then
		saveTrust(header(headers, "x-ketamine-trust"))
		notify("Ketamine", "Verified. Loading...", 4)
		return run(b)
	elseif s == 403 then
		fail(b)
	elseif s == 404 then
		fail("verification expired, run the script again")
	elseif s ~= 202 then
		check(s, b)
	end
end
fail("verification timed out, run the script again")
