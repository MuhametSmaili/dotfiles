local M = {}
local log = hs.logger.new("rich-paste")

local RELEASE_TIMEOUT = 2 -- seconds to wait for the hotkey modifiers to be released

-- Send Cmd+V once the Meh keys are up, so the app sees Cmd+V instead of Ctrl+Alt+Shift+Cmd+V.
-- Skips the paste if the clipboard or the frontmost app changed in the meantime.
local function paste_when_released(app, clipboard)
	local deadline = hs.timer.secondsSinceEpoch() + RELEASE_TIMEOUT
	local poll
	poll = hs.timer.doEvery(0.03, function()
		local mods = hs.eventtap.checkKeyboardModifiers()
		local held = mods.ctrl or mods.alt or mods.shift or mods.cmd
		if held and hs.timer.secondsSinceEpoch() < deadline then
			return
		end
		poll:stop()
		if held then
			return log.w("Modifiers still held; converted text left on clipboard")
		end
		if hs.pasteboard.changeCount() ~= clipboard or hs.application.frontmostApplication() ~= app then
			return
		end
		hs.eventtap.keyStroke({ "cmd" }, "v", 0, app)
	end)
end

function M.convert()
	local app = hs.application.frontmostApplication()
	local clipboard = hs.pasteboard.changeCount()
	local markdown = hs.pasteboard.getContents()
	if not markdown or not markdown:find("%S") then
		return
	end

	local pandoc = "/opt/homebrew/bin/pandoc"
	if not hs.fs.attributes(pandoc) then
		pandoc = "/usr/local/bin/pandoc"
	end
	local task = hs.task.new(pandoc, function(code, output)
		if code ~= 0 then
			return log.e("Pandoc conversion failed")
		end
		-- Don't overwrite something copied while Pandoc was running.
		if hs.pasteboard.changeCount() ~= clipboard then
			return
		end
		local data = hs.json.decode(output)
		if data and data.text:find("%S") then
			hs.pasteboard.writeAllData({ ["public.html"] = data.html, ["public.utf8-plain-text"] = data.text })
			paste_when_released(app, hs.pasteboard.changeCount())
		end
	end, {
		"--from=gfm",
		"--to=" .. hs.configdir .. "/markdown-paste-writer.lua",
		"--wrap=none",
		"--syntax-highlighting=none",
		"--email-obfuscation=none",
		"--sandbox",
	})
	if not task or not task:setInput(markdown):start() then
		log.e("Could not start Pandoc")
	end
end

return M
