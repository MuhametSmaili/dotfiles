local M = {}
local log = hs.logger.new("rich-paste")

function M.convert()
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
