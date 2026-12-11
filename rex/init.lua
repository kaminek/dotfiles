-- Migrated from ~/.config/tmux/tmux.conf (prefix ctrl+a)
rex.bind("ctrl+a>a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>ctrl+l", "pane.send_key", { key = "ctrl+l" })
rex.bind("ctrl+a>v", "pane.split", { direction = "right" })
rex.bind("ctrl+a>h", "pane.split", { direction = "down" })
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("shift+left", "client.tab.previous")
rex.bind("shift+right", "client.tab.next")
rex.bind("ctrl+a>shift+j", "session.next")
rex.bind("ctrl+a>shift+k", "session.previous")
rex.bind("ctrl+a>shift+h", "session.previous")
rex.bind("ctrl+a>shift+l", "session.next")
rex.bind("ctrl+a>t", "session.switch") -- fzf session picker
-- vim-tmux-navigator: ctrl+h/j/k/l focus panes (no prefix)
rex.bind("ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+l", "pane.focus", { direction = "right" })
-- tmux default: prefix + arrows focus panes
rex.bind("ctrl+a>left", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>down", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>up", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>right", "pane.focus", { direction = "right" })
-- tmux built-in defaults (prefix ctrl+a)
rex.bind("ctrl+a>shift+5", "pane.split", { direction = "right" }) -- %
rex.bind("ctrl+a>shift+'", "pane.split", { direction = "down" }) -- "
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>o", "pane.focus_next")
rex.bind("ctrl+a>shift+1", "pane.move_to_new_tab") -- !
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("ctrl+a>shift+7", "client.tab.close") -- &
rex.bind("ctrl+a>,", "client.tab.rename")
rex.bind("ctrl+a>shift+4", "session.rename") -- $
rex.bind("ctrl+a>s", "session.switch")
rex.bind("ctrl+a>w", "pane.go_to")
rex.bind("ctrl+a>shift+9", "session.previous") -- (
rex.bind("ctrl+a>shift+0", "session.next") -- )
rex.bind("ctrl+a>[", "pane.copy_mode.enter")
rex.bind("ctrl+a>pageup", "pane.copy_mode.enter")
rex.bind("ctrl+a>]", "pane.paste")
rex.bind("ctrl+a>l", "client.navigate.back") -- last-window
rex.bind("ctrl+a>;", "client.navigate.back") -- last-pane
rex.bind("ctrl+a>shift+[", "pane.move", { direction = "left" }) -- { swap pane
rex.bind("ctrl+a>shift+]", "pane.move", { direction = "right" }) -- } swap pane
rex.bind("ctrl+a>shift+e", "pane.balance") -- E spread evenly
rex.bind("ctrl+a>f", "pane.go_to") -- find-window
rex.bind("ctrl+a>i", "pane.view_activity") -- agents waiting/done
rex.bind("ctrl+a>shift+;", "client.palette.toggle") -- : command prompt
rex.bind("ctrl+a>shift+/", "client.palette.toggle") -- ? list keys
rex.action{
  name = "new_named_tab",
  title = "New Named Tab",
  run = function()
    rex.client.queue("client.tab.new", {})
    rex.client.queue("client.tab.rename", {})
  end,
}
rex.bind("ctrl+a>shift+c", "new_named_tab") -- C new window with name
for i = 1, 9 do
	rex.bind("ctrl+a>" .. i, "client.tab.goto", { index = i })
end
-- resize panes with prefix + shift+arrows
rex.bind("ctrl+a>shift+up", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+a>shift+down", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+a>shift+left", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+a>shift+right", "pane.resize", { amount = 5, direction = "right" })
-- close pane; if it's the tab's only pane, close the tab
rex.action{
  name = "close_pane_or_tab",
  title = "Close Pane or Tab",
  run = function(ctx)
    local view = rex.session.view{}
    for _, w in ipairs(view and view.windows or {}) do
      local n, here = 0, false
      for _, l in ipairs(w.layers or {}) do
        for _, b in ipairs(l.blocks or {}) do
          n = n + 1
          if b.block_id == ctx.block_id then here = true end
        end
      end
      if here then
        return rex.client.queue(n == 1 and "client.tab.close" or "pane.close", {})
      end
    end
    rex.client.queue("pane.close", {})
  end,
}
rex.bind("cmd+w", "close_pane_or_tab")
rex.bind("ctrl+a>x", "close_pane_or_tab")

-- Program Resume: restart these after a reboot. Programs that don't report
-- (OSC 7577) need detect = true. Each rule matches an exact argv shape.
-- ponytail: one file / one host only; add rules for other shapes if needed.
rex.set("resume.trust.ssh", {
  command = { "ssh", rex.match.any },
  flags = { ["-A"] = "keep" },
  detect = true,
})
rex.set("resume.trust.nvim", {
  command = { "nvim", rex.match.any },
  -- nix wrapper injects --cmd; it re-adds it on restart
  flags = { ["--cmd"] = { "drop", values = 1 } },
  detect = true,
})
