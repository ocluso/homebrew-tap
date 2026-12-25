# ocluso/homebrew-tap

```bash
brew install ocluso/tap/ocluso
```

[Ocluso](https://github.com/ocluso/ocluso) keeps API tokens in your keychain and lets commands and AI agents use them without reading them.

The Mac app, with the CLI:

```bash
brew install --cask ocluso/tap/ocluso-app
```

## How this tap is kept up to date

Nobody has to edit the formula or the cask, and a release pushes nothing here.
Every hour [`update.yml`](.github/workflows/update.yml) runs [`update.sh`](update.sh), which
reads the latest release of `ocluso/ocluso` and writes `Formula/ocluso.rb` and
`Casks/ocluso-app.rb` from it. Before it writes, each file of the release must pass

```bash
gh attestation verify FILE --repo ocluso/ocluso
```

for the release workflow and that release's tag: GitHub's signed statement that the workflow
built that very file. A file without one stops the update. The cask waits until the release
has `Ocluso.zip`.

To change what the formula or the cask says, change the text in `update.sh`. `./test.sh`
tries it against the real release without changing anything; pull requests run it.

Right after a release, without waiting for the hour:

```bash
gh workflow run update.yml --repo ocluso/homebrew-tap
```

