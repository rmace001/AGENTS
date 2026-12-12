# Mac Seasoning v2.0

New MacBook Pro setup for Apple Silicon and zsh. The main steps follow the order I used. Version numbers labeled **recorded** describe this Mac, not what Homebrew or nvm will necessarily install next time. Run the commands by section, not as one script: some steps need browser sign-in, a permissions decision, or a review before proceeding.

## 1. Set up Chrome

Download Google Chrome from Google, move it to Applications, and sign in to the Chrome profiles and accounts you need.[1] Set it as the default browser in **System Settings → Desktop & Dock → Default web browser**.[2]

## 2. Install Rex

Download Rex from Superlogical and open it.[3] In Rex, open the command palette (`⌘⇧P`), choose **Install Rex for Agents**, and review which agents it will configure. `rex skill status` reports what Rex installed. Hermes is not listed among Rex's automatic setup targets in the Rex docs; from a Hermes session inside Rex, use `rex skill show` to read Rex's instructions if needed.[4]

Follow the Rex onboarding prompts for permissions. On this Mac I granted Full Disk Access; repeat that only if you want it for the features you use. It is a broad permission, not a prerequisite for installing the developer tools below.[5][24] Rex is my terminal. Leave any existing Ghostty installation in place, and defer deciding which Rex settings to track.

## 3. Install the Xcode Command Line Tools

```zsh
xcode-select --install
```

Click **Install** in the macOS dialog and wait for it to finish. Check with `xcode-select -p`; `/Library/Developer/CommandLineTools` is the expected path for the standalone tools. Full Xcode is not needed for this setup.[6]

## 4. Install Homebrew

Use the official installer. Review its prompts, then follow the **Next steps** it prints. On this Apple Silicon Mac, those steps put Homebrew on the zsh login PATH via `~/.zprofile`, not `~/.zshrc`.[7]

```zsh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

On a fresh Mac, if the installer hasn't already added the line, add it once. The check below skips a symlinked profile so it won't write into a dotfiles repo. The `eval` makes `brew` available in the current shell immediately.[7]

```zsh
brew_shellenv='eval "$(/opt/homebrew/bin/brew shellenv zsh)"'
if [[ ! -L ~/.zprofile ]] && ! grep -Fqx "$brew_shellenv" ~/.zprofile 2>/dev/null; then
  printf '\n%s\n' "$brew_shellenv" >> ~/.zprofile
fi
eval "$(/opt/homebrew/bin/brew shellenv zsh)"
command -v brew
brew --version
```

The AGENTS installer later replaces `~/.zprofile` with a repo config that already sets the Apple Silicon Homebrew PATH. Don't append the Homebrew initialization to that symlink again.[13]

## 5. Set up Python and Go

I installed pyenv before applying the dotfiles. Initialize it in the current shell as shown; the AGENTS zsh config handles future shells after step 9, so there's no need to append a second copy to `~/.zshrc`. Leave the system Python alone. `pyenv install 3.13` selects the latest available 3.13 patch known to that pyenv installation; `pyenv global` sets pyenv's user default. Use a project's `.python-version` or `pyenv local` if it requires a different version.[8][13]

```zsh
brew install pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d "$PYENV_ROOT/bin" ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - zsh)"
pyenv install -s 3.13
pyenv global 3.13
python --version
```

If you're deliberately not applying the AGENTS dotfiles, use pyenv's zsh setup instructions to persist initialization instead.[8]

Install Go separately; it is not in the AGENTS Brewfile. Recorded versions: Python 3.13.18 and Go 1.27.5.[9][13]

```zsh
brew install go
go version
```

## 6. Set up GitHub SSH

Reuse an existing key if appropriate. Otherwise, generate an Ed25519 key for this Mac. Use your own email, choose a passphrase, and don't overwrite an existing key. The remaining examples assume the default filename; substitute yours if you used another.[10]

```zsh
ssh-keygen -t ed25519 -C 'YOUR_EMAIL@example.com'
```

Edit `~/.ssh/config` to add or merge this block; don't append a second GitHub block blindly. Omit `UseKeychain yes` if the key has no passphrase.[10]

```sshconfig
Host github.com
  AddKeysToAgent yes
  UseKeychain yes
  IdentityFile ~/.ssh/id_ed25519
```

```zsh
eval "$(ssh-agent -s)"
/usr/bin/ssh-add --apple-use-keychain ~/.ssh/id_ed25519
pbcopy < ~/.ssh/id_ed25519.pub
```

For an unencrypted key, use `/usr/bin/ssh-add ~/.ssh/id_ed25519` without the Keychain flag. On GitHub, go to **Settings → SSH and GPG keys → New SSH key** and paste only the `.pub` key. On the first connection, compare the host fingerprint with GitHub's published fingerprints before accepting it. `ssh -T` can return status 1 even when authentication succeeds; look for the message greeting your GitHub username.[10][11]

```zsh
ssh -T git@github.com
```

## 7. Install Hermes and clone the dotfiles, without applying them yet

Use the official Hermes installer, then open a fresh shell if `hermes` isn't on PATH. Run `hermes setup` if the installer hasn't already completed setup and sign-in. `hermes doctor` is the read-only diagnostic starting point.[12]

```zsh
curl -fsSL https://hermesagent.com/install.sh | bash
```

Ask Hermes to clone `git@github.com:rmace001/AGENTS.git` into `~/Code/AGENTS` over SSH **only**, with no installer or Brewfile run yet. The manual equivalent is below. If the directory exists, inspect that checkout and its remote rather than cloning over it.[13]

```zsh
mkdir -p "$HOME/Code"
git clone git@github.com:rmace001/AGENTS.git "$HOME/Code/AGENTS"
git -C "$HOME/Code/AGENTS" remote -v
```

## 8. Install Hammerspoon 1

I downloaded the [1.1.1 release ZIP](https://github.com/Hammerspoon/hammerspoon/releases/tag/1.1.1), extracted it, and dragged `Hammerspoon.app` into Applications.[14] Use **Hammerspoon 1** for this setup: Hammerspoon 2 is a separate app with a different configuration, and AGENTS links a Lua config for version 1.[13][16]

Open Hammerspoon. In its preferences, turn off crash reporting if you want to match this Mac. Enable **Hammerspoon** in **System Settings → Privacy & Security → Accessibility** so window-management shortcuts work.[15] Alternatively, on a Mac with no existing app, `brew install --cask hammerspoon` installs Hammerspoon 1, or let the Brewfile install it in step 9. Use one install route, not both.[25]

## 9. Apply the AGENTS environment

When ready, ask Hermes to inspect the existing shell files and preview the symlinks first. `install.sh` backs up files that it would replace. Have Hermes preserve only machine-specific settings not already supplied by the repo in untracked overlays (`~/.zprofile.local`, `~/.zshrc.local`, etc.). In particular, preserve `~/.local/bin` on PATH if that's where the Hermes launcher is and the new login shell can't find it. Put any Git name/email overrides in `~/.gitconfig.local` or the individual repo, not in the tracked Git config.[13]

```zsh
cd "$HOME/Code/AGENTS"
./install.sh --dry-run
```

If Hammerspoon is already in `/Applications` but isn't managed by Homebrew, first try `brew install --cask --adopt hammerspoon`. Adoption only works when the existing app matches the cask's artifact. If it doesn't match, keep the app, and use `HOMEBREW_BUNDLE_CASK_SKIP='ghostty hammerspoon'` in both commands below instead of forcing an overwrite.[17][25]

After reviewing the dry run, install the Brewfile dependencies and apply the dotfiles. We skip installing Ghostty on a fresh Rex machine; this does not uninstall Ghostty if it is already present. `--no-upgrade` avoids routine upgrades of existing Brewfile entries, though Homebrew may still upgrade a required dependency.[13][17]

```zsh
HOMEBREW_BUNDLE_CASK_SKIP=ghostty brew bundle install --no-upgrade --file=configs/Brewfile
HOMEBREW_BUNDLE_CASK_SKIP=ghostty brew bundle check --no-upgrade --file=configs/Brewfile
```

Once the bundle check passes:

```zsh
./install.sh
./install.sh --dry-run
```

Open a new Rex shell and verify `command -v hermes`, `pyenv --version`, and `nvm --version`. The AGENTS shell config auto-attaches to tmux, even in Rex. The installer still links the Ghostty config even if the Ghostty cask was skipped; it does not configure Rex. Choose **Reload Config** in Hammerspoon after applying the symlinks.[13]

## 10. Install Node through nvm and set the default

The AGENTS Brewfile already installs Homebrew's `nvm` formula, and the AGENTS zsh config loads it. Don't run the upstream nvm installer on top of this setup. If you're setting up without the Brewfile, `brew install nvm` supplies the formula, but you still need to follow its setup caveats (`brew info nvm`) so zsh loads it. Homebrew notes that upstream nvm doesn't support the Homebrew installation method; this guide uses it intentionally to match the dotfiles.[13][18]

To reproduce this Mac, use the recorded Node version, 26.15.0. It was an LTS release, not a standing instruction to install whatever is newest.[19][20]

```zsh
nvm install 26.15.0
nvm alias default 26.15.0
nvm version default
node -v
npm -v
```

For a future machine, prefer the version the project specifies (`nvm install` in a repo with `.nvmrc`). If there is no required version and you want the latest LTS, use `nvm install --lts`, then set the default to the exact version you installed with `nvm alias default "$(nvm current)"`. Use `nvm install node` only if you explicitly want the newest Current release rather than LTS.[19]

## 11. Install and select your usual Hermes profile

Use your trusted profile source; it's not recorded in these notes. If it's a profile distribution (repo or directory containing `distribution.yaml`), run `hermes profile install SOURCE` and review the manifest preview. If it's your own exported `.tar.gz`, use `hermes profile import /path/to/profile.tar.gz` instead. Only import trusted archives or distributions; profile files may include sensitive data or executable customizations.[22]

Run `hermes profile list`, then try the installed profile with `hermes -p NAME`. To make it the default when launching plain `hermes`, run `hermes profile use NAME`. Replace `NAME` with the actual profile name. Complete any required sign-in in that profile.[23]

## Optional: VS Code

This appeared in the original draft but wasn't in the command history or installed as a Homebrew cask on this Mac. If you want it, run `brew install --cask visual-studio-code` and add only the extensions your projects need.[21]

## Sources

[1] https://www.google.com/chrome — Google Chrome download
[2] https://support.apple.com/en-us/102362 — Apple: change the default web browser
[3] https://www.superlogical.com/rex — Superlogical: download Rex
[4] https://www.superlogical.com/rex/docs/automate/agent-skill — Rex: install and use the agent skill
[5] https://support.apple.com/en-us/149699 — Apple: Full Disk Access
[6] https://developer.apple.com/documentation/xcode/installing-the-command-line-tools — Apple: install Command Line Tools
[7] https://docs.brew.sh/Installation.html — Homebrew: installation
[8] https://github.com/pyenv/pyenv — pyenv: installation, setup, and version prefixes
[9] https://formulae.brew.sh/formula/go — Homebrew: Go formula
[10] https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent?platform=mac — GitHub: create and add a macOS SSH key
[11] https://docs.github.com/en/authentication/connecting-to-github-with-ssh/testing-your-ssh-connection — GitHub: test your SSH connection
[12] https://hermesagent.com/docs/getting-started/quickstart — Hermes Agent Quickstart
[13] https://github.com/rmace001/AGENTS — Rogelio’s AGENTS dotfiles repository
[14] https://github.com/Hammerspoon/hammerspoon/releases/tag/1.1.1 — Hammerspoon 1.1.1 release
[15] https://github.com/Hammerspoon/hammerspoon.github.io/blob/master/faq.html — Hammerspoon 1 FAQ: crash reports and Accessibility
[16] https://www.hammerspoon.org — Hammerspoon 2: separate app and configuration
[17] https://docs.brew.sh/Manpage.html — Homebrew manual: bundle options and cask adoption
[18] https://formulae.brew.sh/formula/nvm — Homebrew: nvm formula and upstream support caveat
[19] https://github.com/nvm-sh/nvm — nvm: Node versions, aliases, and LTS
[20] https://nodejs.org/en/blog/release/v26.15.0 — Node.js 26.15.0 (LTS) release
[21] https://formulae.brew.sh/cask/visual-studio-code — Homebrew: Visual Studio Code cask
[22] https://hermesagent.com/docs/user-guide/profile-distributions — Hermes: profile distribution and archive import
[23] https://hermesagent.com/docs/user-guide/profiles — Hermes: profile selection and sticky default
[24] https://www.superlogical.com/rex/changelog — Rex: onboarding for macOS permissions
[25] https://formulae.brew.sh/cask/hammerspoon — Homebrew: Hammerspoon 1 cask
