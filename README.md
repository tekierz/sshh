# sshh - Quick SSH Connection Manager

A simple, cross-platform SSH connection manager with an interactive menu.

![Demo](https://raw.githubusercontent.com/tekierz/sshh/main/demo.gif)

## Features

- 📋 Interactive menu to select SSH connections
- ⚡ Quick connect by number: `sshh 1`
- 🔑 Support for custom ports and identity files
- 🎨 Colorful output with Catppuccin-inspired theme
- 🖥️ Cross-platform: macOS, Linux, Windows (PowerShell/Git Bash)

## Installation

### Homebrew (macOS/Linux)

```bash
brew tap tekierz/tap
brew install sshh
```

### Manual Installation

```bash
# Clone the repository
git clone https://github.com/tekierz/sshh.git
cd sshh

# Make executable and link
chmod +x bin/sshh
ln -s $(pwd)/bin/sshh ~/.local/bin/sshh
```

### Windows

**PowerShell:**
```powershell
# Download and add to your PowerShell profile
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/tekierz/sshh/main/bin/sshh.ps1" -OutFile "$HOME\sshh.ps1"

# Add alias to your profile
Add-Content $PROFILE "`nSet-Alias sshh `"$HOME\sshh.ps1`""
```

**Winget** (coming soon):
```powershell
winget install tekierz.sshh
```

## Usage

```bash
sshh              # Show interactive menu
sshh 1            # Connect to first host directly
sshh list         # List all hosts
sshh edit         # Edit config file
sshh add "Name" "user@host" [port] [identity_file]
sshh remove 3     # Remove third host
sshh help         # Show help
```

## Configuration

The config file is located at `~/.sshh` (or `$env:SSHH_CONFIG` if set).

### Format

```
# Comments start with #
# Format: Name | user@host | port | identity_file

Work Server | admin@192.168.1.100
Home NAS | user@nas.local | 2222
AWS Instance | ubuntu@ec2-xx-xx.compute.amazonaws.com | 22 | ~/.ssh/aws_key.pem
Raspberry Pi | pi@raspberrypi.local
```

- **Name**: Display name for the connection
- **user@host**: SSH connection string (required)
- **port**: SSH port (optional, defaults to 22)
- **identity_file**: Path to SSH key (optional)

## Environment Variables

| Variable | Description |
|----------|-------------|
| `SSHH_CONFIG` | Override config file location |
| `EDITOR` | Editor for `sshh edit` (default: vim) |

## Shell Completions

### Bash

```bash
source /path/to/sshh/share/completions/sshh.bash
```

### Zsh

```bash
fpath=(/path/to/sshh/share/completions $fpath)
```

### Fish

```fish
source /path/to/sshh/share/completions/sshh.fish
```

## License

MIT License - see [LICENSE](LICENSE)

## Contributing

Contributions welcome! Please feel free to submit a Pull Request.
