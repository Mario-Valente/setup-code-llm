# Local AI Coding Assistant Setup

Replace GitHub Copilot with a fully local AI coding assistant using **Ollama** + **Continue.dev**.

## Features

- Inline code autocomplete (like Copilot)
- AI chat with codebase context
- Works offline - no data leaves your machine
- Free and open source

## Requirements

- **OS:** Fedora (or any Linux with systemd)
- **RAM:** 8GB minimum (16GB recommended)
- **Storage:** 2-10GB for models
- **GPU:** Optional but recommended (NVIDIA with CUDA or AMD with ROCm)

## Quick Start

```bash
# Clone or download this repo
git clone <repo-url>
cd setup-code-llm

# Run the setup script
chmod +x setup-ai-local.sh
./setup-ai-local.sh
```

## What the Script Does

1. Installs [Ollama](https://ollama.com) - local LLM runtime
2. Configures Ollama as a systemd service
3. Downloads your chosen coding models
4. Installs [Continue.dev](https://continue.dev) extension for VS Code
5. Creates the Continue configuration pointing to Ollama

## Model Options

During installation, you'll be prompted to choose models:

| Option | Model | Size | Best For |
|--------|-------|------|----------|
| 1 / minimo | qwen2.5-coder:3b | ~2GB | Fast autocomplete, low resources |
| 2 | qwen2.5-coder:7b | ~4.5GB | Balanced performance |
| 3 | qwen2.5-coder:14b | ~9GB | Best quality, needs more VRAM |
| 4 | deepseek-coder:6.7b | ~4GB | Alternative option |
| 1,2 / todos | 3b + 7b | ~6.5GB | Recommended setup |

### Recommended Setup

- **Autocomplete:** `qwen2.5-coder:3b` (fast responses)
- **Chat:** `qwen2.5-coder:7b` (better reasoning)

## Usage

### VS Code Shortcuts

| Action | Shortcut |
|--------|----------|
| Accept autocomplete | `Tab` |
| Open AI chat | `Ctrl+L` |
| Add code to chat | Select code + `Ctrl+L` |
| Inline edit | `Ctrl+I` |
| Refactor selection | `Ctrl+Shift+R` |

### Autocomplete

Just start typing - suggestions appear automatically as ghost text. Press `Tab` to accept.

### Chat with Context

1. Press `Ctrl+L` to open the chat panel
2. Ask questions about your code
3. Use `@codebase` to search your entire project
4. Use `@file` to reference specific files

### Inline Editing

1. Select code you want to modify
2. Press `Ctrl+I`
3. Describe the change you want
4. Review and accept the diff

## Manual Installation

If you prefer to install manually:

### 1. Install Ollama

```bash
curl -fsSL https://ollama.com/install.sh | sh
sudo systemctl enable --now ollama
```

### 2. Download Models

```bash
ollama pull qwen2.5-coder:3b
ollama pull qwen2.5-coder:7b
```

### 3. Install Continue Extension

```bash
code --install-extension continue.continue
```

### 4. Configure Continue

Create `~/.continue/config.json`:

```json
{
  "models": [
    {
      "title": "Qwen Coder (Chat)",
      "provider": "ollama",
      "model": "qwen2.5-coder:7b"
    }
  ],
  "tabAutocompleteModel": {
    "title": "Qwen Coder (Autocomplete)",
    "provider": "ollama",
    "model": "qwen2.5-coder:3b"
  }
}
```

## Useful Commands

```bash
# List installed models
ollama list

# Test a model in terminal
ollama run qwen2.5-coder:7b "Write a Python hello world"

# Remove a model
ollama rm qwen2.5-coder:3b

# Check Ollama service status
systemctl status ollama

# Restart Ollama service
sudo systemctl restart ollama

# View Ollama logs
journalctl -u ollama -f
```

## Troubleshooting

### Autocomplete not working

1. Check if Ollama is running:
   ```bash
   curl http://localhost:11434/api/tags
   ```

2. Restart Ollama:
   ```bash
   sudo systemctl restart ollama
   ```

3. Reload VS Code window: `Ctrl+Shift+P` → "Reload Window"

### Slow responses

- Use a smaller model (`qwen2.5-coder:3b`)
- Ensure GPU acceleration is working:
  ```bash
  ollama run qwen2.5-coder:3b --verbose
  ```

### High memory usage

- Use quantized models (default)
- Close unused models:
  ```bash
  # Models unload automatically after 5 minutes of inactivity
  ```

## Configuration

Continue config location: `~/.continue/config.json`

### Adjust Autocomplete Speed

```json
{
  "tabAutocompleteOptions": {
    "debounceDelay": 300,
    "maxPromptTokens": 1024
  }
}
```

### Add More Context Providers

```json
{
  "contextProviders": [
    { "name": "code" },
    { "name": "docs" },
    { "name": "terminal" },
    { "name": "codebase" }
  ]
}
```

## Resources

- [Ollama Documentation](https://ollama.com)
- [Continue.dev Documentation](https://docs.continue.dev)
- [Qwen2.5-Coder Models](https://ollama.com/library/qwen2.5-coder)

## License

MIT
