# claude-statusline

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Shell: bash](https://img.shields.io/badge/shell-bash-4EAA25?logo=gnubash&logoColor=white)
![Claude Code](https://img.shields.io/badge/Claude%20Code-status%20line-D97757)

A custom **status line for [Claude Code](https://claude.com/claude-code)**, Anthropic's CLI. It shows which model you're on, its effort level, and how full the context window is, colored so you can tell at a glance when you're close to the limit.

![Claude Code status line showing model, effort level, and context usage](screenshot.png)

![Status line at 23%, 64%, and 88% context used, in green, orange, and red](states.png)

- **Model** in blue
- **Effort level** in plum (hidden for models without effort support)
- **Context used**: green, then orange at 50%, then red at 80%, followed by tokens used / window size

The colors are mid-tone 256-color codes, so they stay readable on both light and dark terminal themes.

## Requirements

- bash
- [`jq`](https://jqlang.org/) (`brew install jq` / `apt install jq`)

## Install

### Quick install

This downloads the script and adds the `statusLine` entry to `~/.claude/settings.json`, keeping all your other settings:

```sh
url=https://raw.githubusercontent.com/fireseasonnow/claude-statusline/main/statusline.sh
f=~/.claude/settings.json
mkdir -p ~/.claude &&
  curl -fsSL -o ~/.claude/statusline.sh "$url" &&
  chmod +x ~/.claude/statusline.sh &&
  { [ -s "$f" ] || echo '{}' > "$f"; } &&
  jq '.statusLine = {type: "command", command: "~/.claude/statusline.sh", padding: 0}' \
    "$f" > "$f.tmp" &&
  mv "$f.tmp" "$f"
```

### Manual install

```sh
curl -fsSL -o ~/.claude/statusline.sh \
  https://raw.githubusercontent.com/fireseasonnow/claude-statusline/main/statusline.sh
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
~/.claude/statusline.sh <<'EOF'; echo
{"model": {"display_name": "Opus 5"}, "effort": {"level": "high"},
 "context_window": {"total_input_tokens": 420000, "context_window_size": 1000000}}
EOF
```

To run the test suite from a clone:

```sh
./test.sh
```

## License

MIT
