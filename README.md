# Homebrew Tap for PySAD

Official Homebrew tap for the C11 / C++20 native SDK of [PySAD](https://github.com/selimfirat/pysad).

## Install

```bash
brew tap selimfirat/tap
brew install pysad
```

Or in a single command:

```bash
brew install selimfirat/tap/pysad
```

## Notes

- `Formula/pysad.rb` is automatically updated by release CI in `selimfirat/pysad`.
- Installs headers (`pysad.h`, `pysad.hpp`), static library (`libpysad.a`), CMake config (`find_package(pysad)`), and `pkg-config` metadata (`pysad.pc`).
