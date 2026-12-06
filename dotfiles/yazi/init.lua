-- https://github.com/yazi-rs/plugins/tree/main/git.yazi
require("git"):setup {
	-- Order of status signs showing in the linemode
	order = 1500,
}

-- https://github.com/Rolv-Apneseth/starship.yazi
require("starship"):setup({
	config_file = (os.getenv("XDG_CONFIG_HOME")
				or os.getenv("HOME") .. "/.config")
			.. "/yazi/starship.toml",
	show_right_prompt = true
})
-- https://github.com/yazi-rs/plugins/tree/main/full-border.yazi
require("full-border"):setup()

-- https://github.com/yazi-rs/plugins/tree/main/term-cwd.yazi
require("term-cwd"):setup()
