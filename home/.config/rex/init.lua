-- Rex config migrated from tmux, Herdr, Ghostty, kitty and iTerm2.

-- tmux (~/.tmux.conf), prefix ctrl+s
rex.bind("ctrl+s>ctrl+s", "pane.send_key", { key = "ctrl+s" })
rex.bind("ctrl+s>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+s>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+s>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+s>r", "client.config.reload")
rex.bind("alt+shift+h", "client.tab.previous")
rex.bind("alt+shift+l", "client.tab.next")
rex.bind("ctrl+s>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+s>shift+5", "pane.split", { direction = "right" })

-- kitty (~/.config/kitty/kitty.conf), kitty_mod = ctrl+shift
rex.bind("ctrl+shift+enter", "pane.split", { direction = "auto" })
rex.bind("ctrl+shift+n", "client.window.new")
rex.bind("ctrl+shift+w", "pane.close")
rex.bind("ctrl+shift+]", "pane.focus_next")
rex.bind("ctrl+shift+[", "pane.focus_previous")
rex.bind("ctrl+shift+right", "client.tab.next")
rex.bind("ctrl+shift+left", "client.tab.previous")
rex.bind("ctrl+shift+t", "client.tab.new")
rex.bind("ctrl+shift+q", "client.tab.close")
rex.bind("ctrl+shift+.", "client.tab.move", { direction = "forward" })
rex.bind("ctrl+shift+,", "client.tab.move", { direction = "backward" })
rex.bind("ctrl+alt+shift+t", "client.tab.rename")
rex.bind("ctrl+shift+=", "client.font.increase")
rex.bind("ctrl+shift+-", "client.font.decrease")
rex.bind("ctrl+shift+backspace", "client.font.reset")
