# claude-statusline

A compact status line for [Claude Code](https://claude.com/claude-code): model, effort level, and context-window usage.

![screenshot](screenshot.png)

```
Opus 5 · high · 0% 0/1000k
```

- **Model** in blue
- **Effort level** in plum (hidden for models without effort support)
- **Context used**: green, then orange at 50%, then red at 80%, followed by tokens used / window size

The colors are mid-tone 256-color codes, so they stay readable on both light and dark terminal themes.

## Requirements

- bash
- [`jq`](https://jqlang.org/) (`brew install jq` / `apt install jq`)

## Install

```sh
curl -o ~/.claude/statusline.sh https://raw.githubusercontent.com/fireseasonnow/claude-statusline/main/statusline.sh
chmod +x ~/.claude/statusline.sh
```

Then add this to `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "~/.claude/statusline.sh",
    "padding": 0
  }
}
```

The status line updates on the next message in Claude Code.

## Test it

```sh
echo '{"model":{"display_name":"Opus 5"},"effort":{"level":"high"},"context_window":{"used_percentage":42,"total_input_tokens":420000,"context_window_size":1000000}}' | ~/.claude/statusline.sh; echo
```

## License

MIT
