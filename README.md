# Dictator

Dictator (`Dictator.app`; the command line tool is `agent-harness`) runs an AI agent ([Hermes Agent](https://github.com/NousResearch/hermes-agent)) in an isolated Linux VM on your Mac and connects it to Telegram for macOS, where it is the **AI Assistant** chat. It reads and acts in Telegram within the permissions you set, builds add-ons, widgets and screen changes with Loom, and controls the Mac only when you allow it.

The model key never enters the VM: the app's proxy adds it.

## Prerequisites

- Access to the private [Telegram for macOS](https://github.com/TelegramMessenger/telegram-macos) repository
- An SSH key with access to the `telegram-ios` repository on GitLab
- Xcode 26 or later
- macOS 14 or later

## Build Steps

### Step 1: Clone Telegram for macOS Repository

**Important:** Dictator is not a standalone repository; it is built inside the Telegram for macOS checkout at `tools/agent-harness`.

```bash
mkdir -p ~/telegram-macos && cd ~/telegram-macos
git clone https://github.com/TelegramMessenger/telegram-macos.git .
```

### Step 2: Initialize Submodules

```bash
git submodule update --init -- packages/Loom submodules/telegram-ios
git submodule update --init --recursive -- tools/agent-harness
```

### Step 3: Build Dictator

```bash
cd tools/agent-harness
./build.sh
```

### Step 4: Install (Optional)

```bash
cp -R tools/agent-harness/bin/Dictator.app /Applications/
open /Applications/Dictator.app
```

## Build Instructions

### Quick Start

```bash
./build.sh
```

This builds a macOS Intel application for **macOS 13+**.

### Build Script Options

| Variable | Default | Description |
|----------|---------|-------------|
| `APP_NAME` | `MyApp` | Name of the application |
| `BUILD_CONFIG` | `release` | Build configuration: `release` or `debug` |
| `DEPLOYMENT_TARGET` | `13.0` | Minimum macOS version |
| `ARCH` | `x86_64` | Target architecture (Intel) |

### Common Build Commands

```bash
# Build release version (default)
./build.sh

# Build debug version  
BUILD_CONFIG=debug ./build.sh

# Change app name
APP_NAME=Dictator ./build.sh

# Target older macOS (requires Swift 5.9+)
DEPLOYMENT_TARGET=12.0 ./build.sh
```

### Output

- Binary: `.build/release/MyApp` (or `.build/debug/`)
- DMG package: `build_artifacts/MyApp-macos-intel-13.0.dmg`

### Automated Builds

For CI/CD, you can skip interactive prompts:

```bash
BUILD_CONFIG=release DEPLOYMENT_TARGET=13.0 APP_NAME=Dictator ./build.sh
```

## Start here

1. Build and run it inside a telegrammacos checkout: `./build.sh`, then open `bin/Dictator.app` ([setup](docs/setup.md)).
2. Press **Connect** in Home and accept in Telegram; choose a model; the **AI Assistant** chat appears at the top of Telegram's chat list.

## Documentation

- [Setting up Dictator](docs/setup.md): Getting started, setting it up with another AI agent, installing, and running it.
- [How Dictator is built](docs/architecture.md): The pieces, what isolates the agent, and the VM's storage.
- [Using Dictator](docs/usage.md): Chat commands, the command line, agents working together, and Loom widgets.
- [Diagnostics, crash reports and tests](docs/support.md): What to collect for a bug report, where crash reports go, and how to run the tests.
- [Building UI with Loom](docs/building-ui.md): add-ons, Telegram's own screens, widgets and games, and where to find the Loom docs.
- [Contributing](CONTRIBUTING.md): where things live, how a Telegram action is wired, the protocol, localization.
