rex.bind("cmd+enter", "pane.split.down")
rex.bind("cmd+shift+enter", "pane.split.right")

rex.bind("cmd+left", "pane.focus.left")
rex.bind("cmd+down", "pane.focus.down")
rex.bind("cmd+up", "pane.focus.up")
rex.bind("cmd+right", "pane.focus.right")

rex.bind("cmd+shift+left", "pane.resize", { direction = "left" })
rex.bind("cmd+shift+down", "client.tab.next")
rex.bind("cmd+shift+up", "client.tab.previous")
rex.bind("cmd+shift+right", "pane.resize", { direction = "right" })

rex.bind("cmd+w", "session.switch")
rex.bind("cmd+g", "pane.go_to")
