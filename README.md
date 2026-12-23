# hongkongkiwi tap

Homebrew tap for command line tools of [hongkongkiwi](https://github.com/hongkongkiwi) projects. Every formula installs the prebuilt release binary for your platform (macOS Intel or Apple silicon, Linux x86-64 or arm64).

## Formulas

| Formula | Installs | Upstream | Install |
| --- | --- | --- | --- |
| [`elevenlabs-cli`](Formula/elevenlabs-cli.rb) | `elevenlabs-cli`, an unofficial CLI for the ElevenLabs text-to-speech API | [elevenlabs-cli](https://github.com/hongkongkiwi/elevenlabs-cli) | `brew install hongkongkiwi/tap/elevenlabs-cli` |

Each command taps this repository on first use. To upgrade, run `brew update` and then `brew upgrade <formula>`.

## elevenlabs-cli

ElevenLabs CLI is community-built and not an official ElevenLabs release. Its repository is archived, so v0.1.8 is the last release.

```bash
elevenlabs-cli --version
export ELEVENLABS_API_KEY="your-api-key"
elevenlabs-cli tts "Homebrew install is working" --output hello.mp3
```

Related repositories: [Windows Scoop bucket](https://github.com/hongkongkiwi/scoop-elevenlabs-cli), [GitHub Actions integration](https://github.com/hongkongkiwi/action-elevenlabs-cli) and [AI-agent skill package](https://github.com/hongkongkiwi/skill-elevenlabs-cli). Please report problems there or in the main repository, not here.

## Keeping formulas current

[sources.yml](sources.yml) names, for every formula, the repository it is built from and how that repository's release assets are named. [auto-update.yml](.github/workflows/auto-update.yml) runs [scripts/update-formula.rb](scripts/update-formula.rb) once a day and on demand (Actions tab, with an optional formula and tag), makes one commit per formula that changed, and then starts a Formula CI run, because GitHub starts none for commits made with the workflow's own token.

The script reads the upstream's latest or a given release through the GitHub API, requires the release's checksums file to list every asset the formula installs and every download to match it, and then rewrites only the `version`, `url` and `sha256` lines. A formula is left untouched when any check fails.

```sh
ruby scripts/update-formula.rb                         # every formula, latest release
ruby scripts/update-formula.rb elevenlabs-cli v0.1.7   # one formula, a given release
ruby scripts/update-formula.rb --check                 # report only; exit status 1 when out of date
```

If Homebrew 6 or newer refuses a formula installed by its short name, trust it first: `brew trust --formula hongkongkiwi/tap/<formula>`.

## License

MIT, as is `elevenlabs-cli`.
