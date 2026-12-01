# ADR 0001: Bash CLI and shared Homebrew tap

Status: Implemented; verification pending.

Use macOS system Bash 3.2 and standard utilities, a NUL-delimited sorted file list, and temporary output in the destination directory. No process substitution. Preserve source contents and replace the destination only after successful generation.

Publish tag-driven releases through GitHub Actions. Reuse JoergBrors/homebrew-tap and its existing Formula validation. Use a scoped HOMEBREW_TAP_TOKEN only for publication, never for test installation. No force pushes, no downgrade, no Apple signing. Leave MacSnip untouched.

Tradeoffs: file-level TOC only, relative links unchanged, no symlink traversal, existing destination replaced. Public distribution license requires owner confirmation. CI and Homebrew end-to-end validation remain required before release.
