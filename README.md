# mdmerge

Merge Markdown files into a single document with a clickable file-level table of contents.

## Install (after first successful release)

```bash
brew install joergbrors/tap/mdmerge
```

## Usage

```bash
mdmerge ~/repro/usenetstudio ~/Downloads/usenetstudio.md
mdmerge --norecursive ./docs ./merged.md
mdmerge --help
mdmerge --version
```

Recursive by default; case-insensitive .md extension, sorted paths, hidden directories included.
The output file and its hard links are excluded. Existing output is replaced after successful generation.
Relative links and images are not rewritten. Symbolic links are not followed.

## Development

Run `/bin/bash tests/test.sh`. The CLI targets macOS system Bash 3.2; CI also exercises Linux.
For local development run `bash bin/mdmerge` or set its executable bit.

## Release

1. Update VERSION in bin/mdmerge and the expected version in tests/test.sh.
2. Commit and verify CI on main.
3. Create and push a matching tag (e.g. v1.0.0).
4. Release and Homebrew runs tests, publishes the GitHub release, generates and checks the Formula, then pushes it to the existing tap.
5. Check the tap validation workflow. Retry a failed release via the Actions re-run feature on the original tag.

Set repository secret HOMEBREW_TAP_TOKEN to a fine-grained token with Contents read/write on JoergBrors/homebrew-tap only. No Apple signing or notarization is needed. Never commit the token. Concurrent changes in the tap may require a rerun; pushes are never forced.

```bash
git tag -a v1.0.0 -m "Release v1.0.0"
git push origin v1.0.0
```

The repository is public; a distribution license must be confirmed by the owner before the first release.
