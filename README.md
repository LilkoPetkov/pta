# pta

pta is a lightweight Zig-based wrapper for the `bat` command. It is designed to speed up your workflow by automatically determining whether to display a file with syntax highlighting or to pipe the output of a command through `bat` with specialized formatting.

## Features

- **Fast File Invocation**: Automatically detects files with extensions and opens them directly in `bat`.
- **Intelligent Piping**: If no file is detected, pta executes the provided arguments as a command and pipes the output into `bat` using `man` page syntax highlighting.
- **System Check**: Verifies that the `bat` binary is present on your system before execution.

## Requirements

- [Zig](https://ziglang.org/) (0.15.2 or later)
- [bat](https://github.com/sharkdp/bat)

## Installation

To build pta from source:

1. Clone the repository.
2. Run the build command:
   ```bash
   zig build -Doptimize=ReleaseFast
   ```
3. The binary will be located in `zig-out/bin/pta`. You can move it to your PATH for easier access.

## Usage

### Viewing Files
If the last argument matches a file pattern (e.g., has an extension), pta will invoke `bat` on that file:
```bash
pta src/main.zig
```

### Piping Command Output
If the arguments do not match a file pattern, pta executes them as a command and pipes the stdout to `bat -l man`:
```bash
pta ls -la
```
This is particularly useful for reading man pages or command outputs that benefit from `bat`'s paging and highlighting.

## Dependencies

- [mvzr](https://github.com/mnemnion/mvzr): Used for regex-based file pattern matching.
