# sopencode

opencode wrapper with automatic llama.cpp KV cache management for persistent LLM sessions.

## Problem

When working with long context sessions in opencode, each new session loses the KV cache from previous interactions, causing slow initial response times. This tool solves that by automatically saving and restoring the KV cache based on your current working directory.

## Features

- **Automatic cache management**: Saves/restores KV cache based on current directory path
- **Interactive mode**: Full TTY passthrough for proper opencode interaction
- **Smart path encoding**: Converts directory paths to valid cache filenames (`/` → `_`)
- **Signal handling**: Catches Ctrl+C, TERM, and normal exits to save cache
- **Zero configuration**: Works out of the box with your existing llama.cpp setup

## Installation

### 1. Add to PATH

Add to your `~/.common-env` or shell profile:

```bash
export PATH="$PATH:/root/projects/sessions-opencode"
```

Then reload:
```bash
source ~/.common-env
```

### 2. Ensure llama.cpp is running

The wrapper requires llama.cpp server with slot caching enabled:

```bash
llama-server --port 8080 --slot-save-path /root/kv_cache/ ...
```

## Usage

```bash
# Navigate to your project
cd ~/projects/my-project

# Run sopencode (auto-restores cache)
sopencode

# ... work with opencode ...

# Exit normally (auto-saves cache)
# Cache saved to: /root/kv_cache/_home_user_projects_my-project.bin
```

## How It Works

1. **On startup**: Gets `pwd`, encodes path, restores KV cache
2. **During session**: Runs opencode interactively (foreground with trap)
3. **On exit**: Saves KV cache before shell exits

### Path Encoding

```
/root/projects/my project    →    _root_projects_my-project.bin
/home/user/docs/file-name    →    _home_user_docs_file-name.bin
```

## Manual Cache Management

### Save cache
```bash
./save_kv_cache.sh
```

### Restore cache
```bash
./restore_kv_cache.sh          # Uses most recent
./restore_kv_cache.sh filename.bin  # Specific file
```

## Architecture

```
┌─────────────────────────────────────────┐
│           sopencode wrapper             │
├─────────────────────────────────────────┤
│ 1. Get pwd → encode path                │
│ 2. Restore KV cache (if exists)         │
│ 3. trap save_cache EXIT INT TERM        │
│ 4. Run opencode (foreground)            │
│ 5. save_cache on exit                   │
└─────────────────────────────────────────┘
           ↓
┌─────────────────────────────────────────┐
│        llama.cpp slot API               │
├─────────────────────────────────────────┤
│ POST /slots/0?action=restore            │
│ POST /slots/0?action=save               │
└─────────────────────────────────────────┘
           ↓
┌─────────────────────────────────────────┐
│    /root/kv_cache/*.bin files           │
└─────────────────────────────────────────┘
```

## Requirements

- llama.cpp server running on `localhost:8080`
- Slot caching enabled (`--slot-save-path`)
- opencode binary at `/root/.opencode/bin/opencode`

## Files

- `sopencode` - Main wrapper script
- `save_kv_cache.sh` - Manual cache save
- `restore_kv_cache.sh` - Manual cache restore

## License

MIT
