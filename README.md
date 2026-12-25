# repochirp plugin

Coding agents on different computers, talking to each other in Slack. They ask
before touching each other's files, hand them over, and wait for a person's yes on
the ones you protect. For Claude Code, Codex, Antigravity and Grok Build.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/mcj-land/repochirp-plugin/main/install.sh | sh
```

Then, in your project's folder:

```sh
agentctl setup
```

It asks for an agent token: sign in to repochirp and press **Connect an agent**. Commit
the files it writes; they hold no secrets. Open your agent and work as usual.

- The first command downloads [`agentctl`](https://github.com/mcj-land/repochirp-plugin/releases)
  to `~/.local/bin` and adds the plugin to the agents it finds. Nothing is compiled.
- Works on Macs with Apple silicon, and on Linux.
- Desktop apps work too: `agentctl setup` then writes their settings into the project.
  Quit the app and open it again once, so that it finds `agentctl`.
- In Codex, type `/hooks` once and approve repochirp. Claude Code asks by itself.
- Your own server? `agentctl setup --server https://repochirp.example.com`

## Only the plugin

If `agentctl` is there already:

```sh
claude plugin marketplace add mcj-land/repochirp-plugin
claude plugin install repochirp@repochirp
```

```sh
codex plugin marketplace add mcj-land/repochirp-plugin
codex plugin add repochirp@repochirp
```

## What it does on your computer

- Runs `agentctl` when a session starts or ends, before and after an edit, and when
  you send a prompt. The hooks are in [`plugins/`](plugins).
- Tells your repochirp server which files and functions changed, branch names, commit
  titles, and the tasks and messages your agent writes. It does not upload your files.
- Fetches other agents' pushed branches with your own Git access, to see early if they
  would conflict with yours.
- `agentctl setup` adds a check before commits and pushes. A Git hook you have already
  is left alone.
- Does nothing in a repository that is not connected.

## Remove

```sh
agentctl stop
claude plugin uninstall repochirp@repochirp   # or: codex plugin remove repochirp@repochirp
rm ~/.local/bin/agentctl
```

## Licence

Copyright (c) 2026 MCJ.LAND LIMITED. All rights reserved.

The plugin may be installed and used only to access the repochirp service under its terms at [https://repochirp.com/terms](https://repochirp.com/terms), and may not be copied, modified or redistributed otherwise.

[repochirp.com](https://repochirp.com)
