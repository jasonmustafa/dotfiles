# TODO

## Persistent Pi floating pane (tmux 3.8)

- [ ] Test and refine the example below with tmux 3.8.
- [ ] Add the toggle script and keybinding to the managed tmux configuration if it works well.

Goal: press **prefix + p** to summon or dismiss a floating Pi pane while its process keeps running. No Herdr or nested tmux session required.

The pane is hidden by moving it to a parking window, so it remains visible in the window list. Restoring briefly joins it to the tiled layout before floating it again. This is an illustrative, untested example, not an installed configuration.

### Toggle script

Proposed path: `~/.config/tmux/toggle-pi.sh`

```sh
#!/bin/sh
target=$(tmux display-message -p '#{pane_id}')
window=$(tmux display-message -p '#{window_id}')
pi=$(tmux show-option -gqv @pi-pane)

if ! tmux display-message -p -t "$pi" '#{pane_id}' >/dev/null 2>&1 \
   || [ -z "$pi" ]; then
    # First invocation: launch Pi floating.
    pi=$(tmux new-pane -P -F '#{pane_id}' \
        -T Pi -x 80% -y 80% -X 10% -Y 10% pi)
    tmux set-option -g @pi-pane "$pi"
elif [ "$(tmux display-message -p -t "$pi" '#{window_id}')" = "$window" ]; then
    # Hide: park the running pane in another window.
    tmux break-pane -d -s "$pi" -n pi-parked
else
    # Restore: bring it here, then float it.
    tmux join-pane -s "$pi" -t "$target"
    tmux break-pane -W -s "$pi" \
        -x 80% -y 80% -X 10% -Y 10%
fi
```

### Keybinding

```tmux
bind p run-shell 'sh ~/.config/tmux/toggle-pi.sh'
```

This overrides the default prefix + p (previous window). Choose another key if needed.

### References

- [tmux 3.7 changelog](https://raw.githubusercontent.com/tmux/tmux/3.7/CHANGES): introduces floating panes.
- [tmux 3.8 changelog](https://raw.githubusercontent.com/tmux/tmux/3.8/CHANGES): improves floating-pane movement, resizing, and floating/tiled conversion.
- [tmux 3.8 manual](https://raw.githubusercontent.com/tmux/tmux/3.8/tmux.1): `new-pane`, `break-pane`, and `join-pane`.
