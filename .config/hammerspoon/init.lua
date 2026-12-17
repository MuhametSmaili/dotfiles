hs = hs
local meh = { "ctrl", "alt", "shift" }

hs.alert.defaultStyle.radius = 6
hs.alert.show("Config reloaded")

local Mic = require("mic")
local Bing = require("bing")
local Ghostty = require("ghostty")
local MarkdownPaste = require("markdown-paste")

-- Leader action that sends a keystroke.
local function keys(mods, key)
	return function()
		hs.eventtap.keyStroke(mods, key, 0)
	end
end

Bing.start()

hs.loadSpoon("GridMouse")
spoon.GridMouse:bindHotkeys({ start = { meh, "g" } })

hs.loadSpoon("Awake")
hs.loadSpoon("CleanMode")
hs.loadSpoon("Leader")

hs.hotkey.bind(meh, "v", MarkdownPaste.convert)

spoon.Leader.create(meh, "space", {
	r = { label = "Reload", action = hs.reload },
	o = {
		label = "Open",
		group = {
			g = { label = "Ghostty", action = spoon.Leader.app("Ghostty") },
			b = { label = "Brave", action = spoon.Leader.app("Brave Browser") },
			t = { label = "Teams", action = spoon.Leader.app("Microsoft Teams") },
			m = {
				label = "Mail",
				action = function()
					hs.application.launchOrFocus(
						hs.application.pathForBundleID("com.microsoft.Outlook") and "Microsoft Outlook" or "Thunderbird"
					)
				end,
			},
			f = { label = "Finder", action = spoon.Leader.app("Finder") },
			o = { label = "Obsidian", action = spoon.Leader.app("Obsidian") },
			d = { label = "Discord", action = spoon.Leader.app("Discord") },
			w = { label = "WhatsApp", action = spoon.Leader.app("WhatsApp") },
		},
	},
	g = {
		label = "Go to",
		group = {
			d = { label = "Downloads", action = Ghostty.openHome("Downloads") },
			["."] = { label = "dotfiles", action = Ghostty.openHome("dotfiles") },
			v = { label = "Vault", action = Ghostty.openHome(".vaults") },
			p = { label = "Projects", action = Ghostty.openHome("Projects") },
			c = { label = "ChatGPT", action = spoon.Leader.open("https://chatgpt.com", "Brave Browser") },
		},
	},
	s = {
		label = "Screenshot",
		group = {
			a = { label = "Area", action = spoon.Leader.open("shotbolt://capture-area") },
			o = { label = "OCR", action = spoon.Leader.open("shotbolt://capture-text") },
			w = { label = "Window", action = spoon.Leader.open("shotbolt://capture-window") },
			f = { label = "Fullscreen", action = spoon.Leader.open("shotbolt://capture-fullscreen") },
			s = { label = "Scrolling", action = spoon.Leader.open("shotbolt://scrolling-capture") },
			h = { label = "History", action = spoon.Leader.open("shotbolt://open-history") },
			r = { label = "Record (macOS)", action = keys({ "shift", "cmd" }, "5") },
		},
	},
	p = {
		label = "Pick",
		group = {
			e = { label = "Emoji", action = keys({ "ctrl", "cmd" }, "space") },
			p = { label = "1Password", action = keys({ "shift", "cmd" }, "space") },
			b = { label = "Color (bg)", action = spoon.Leader.open("pika://pick/background/hex") },
			f = { label = "Color (fg)", action = spoon.Leader.open("pika://pick/foreground/hex") },
		},
	},
	b = {
		label = "Bing",
		group = {
			i = { label = "Info (current)", action = Bing.info },
			r = { label = "Refresh now", action = Bing.refresh },
			p = { label = "Pick region", action = Bing.pickRegion },
			o = { label = "Open folder", action = spoon.Leader.open(os.getenv("HOME") .. "/Pictures/BingWallpapers") },
		},
	},
	t = {
		label = "Toggle",
		group = {
			m = { label = "Mic mute", action = Mic.toggle },
			c = { label = "Awake", action = spoon.Awake.toggle },
			n = { label = "Clean Mode", action = spoon.CleanMode.toggle },
		},
	},
	q = {
		label = "Quit / Session",
		group = {
			l = { label = "Lock screen", action = hs.caffeinate.lockScreen },
			s = { label = "Sleep display", action = hs.caffeinate.systemSleep },
			o = { label = "Log out", action = hs.caffeinate.logOut },
			e = {
				label = "Empty trash",
				action = spoon.Leader.task("/usr/bin/osascript", { "-e", 'tell application "Finder" to empty trash' }),
			},
		},
	},
}, 2.5)
