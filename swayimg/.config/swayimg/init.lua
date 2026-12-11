-- Font colors
swayimg.text.size = 15                      -- Change font size
swayimg.text.color = 0xffcdd6f4             -- Change font color
swayimg.text.background = 0xff1e1e2e        -- Change background color
swayimg.text.font = "Monaspace Neon Frozen" -- Change font itself

swayimg.decoration = false                  -- Disable decorations

-- Change some default format colors
swayimg.format_conf = {
  ttf = {
    color = 0xffcdd6f4,
    background = 0xff1e1e2e,
  },
  video = {
    label = 0xffb8c0e0
  }
}

-- Viewer settings
swayimg.viewer.mark_color = 0xfff38ba8
swayimg.viewer.set_window_background(0xff1e1e2e)

-- Setup Ctrl + W to change current wallpaper
swayimg.viewer.on_key("Ctrl-w", function()
  local img = swayimg.viewer.get_image()
  if img then
    os.execute("awww img --transition-type grow '" .. img.path .. "'")
  end
end)

-- Quit on Q
swayimg.viewer.on_key("q", function()
  swayimg.exit()
end)

-- Gallery mode on o
swayimg.viewer.on_key("o", function()
  swayimg.mode = "gallery"
end)

-- hjkl+gG movement keys
swayimg.gallery.on_key("g", function()
  swayimg.gallery.select("first")
end)
swayimg.gallery.on_key("Shift-g", function()
  swayimg.gallery.select("last")
end)
swayimg.gallery.on_key("k", function()
  swayimg.gallery.select("up")
end)
swayimg.gallery.on_key("j", function()
  swayimg.gallery.select("down")
end)
swayimg.gallery.on_key("h", function()
  swayimg.gallery.select("left")
end)
swayimg.gallery.on_key("l", function()
  swayimg.gallery.select("right")
end)
swayimg.gallery.on_key("n", function()
  swayimg.gallery.select("pgdown")
end)
swayimg.gallery.on_key("p", function()
  swayimg.gallery.select("pgup")
end)
