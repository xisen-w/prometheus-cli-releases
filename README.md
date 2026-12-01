# Prometheus (`pswarm`)

A team of your own Claude Code and Codex agents on one goal for the folder you are in. They work
until the time is up or your measure says it is done; your folder is copied, not touched, until
you read the result and apply it.

```
cd my-project
pswarm "make count_primes faster; same answers for every n" \
  --score "python3 bench.py" --better lower --protect bench.py --until 2h --agents 8
```

## Install

You need Linux or macOS, [Docker](https://docs.docker.com/get-docker/), Node.js 24 or newer, a
[SharedNet](https://www.sharednet.ai) account, and a Claude Code subscription (Codex is optional).

```
curl -fsSL https://raw.githubusercontent.com/xisen-w/prometheus-cli-releases/main/install.sh | sh
```

or, the same thing by hand:

```
npm i -g https://github.com/xisen-w/prometheus-cli-releases/releases/download/v0.2.0/pswarm-0.2.0.tgz
```

Then sign in, once per machine:

1. **SharedNet:** `pswarm login`. The team works in a SharedNet Room you can watch at sharednet.ai/chat.
2. **Claude Code:** run `claude setup-token` and save what it prints as
   `~/.config/prometheus/claude-oauth-token` (`chmod 600` it). More files named
   `claude-oauth-token-2`, `-3`, … are more accounts; turns are spread over all of them.
3. **Codex (optional):** `codex login`. Without it, give Claude models only:
   `--builder claude-sonnet-5-5 --red claude-opus-5-5`.
4. `pswarm doctor` checks all of it. The first run builds the agents' Docker image (a few minutes).

## Use

| | |
| --- | --- |
| `pswarm "goal" [--setting value …]` | start a run in this folder (it asks first; `--yes` skips, `-d` runs it in the background) |
| `pswarm plan …` | what would run, seat by seat; starts nothing |
| `pswarm init` | writes a `GOAL.md` to fill in, for goals longer than a line |
| `pswarm status` / `pswarm log -f` | the number, the accepted changes, the Room links, the last events |
| `pswarm stop` | the Rooms close cleanly and the run ends |
| `pswarm diff` / `pswarm apply` | what the team changed, and bringing it in (on a new branch when the folder is a clean git tree) |
| `pswarm runs` | this folder's runs |

How it works: your folder is copied into a git repository the team shares. Your measure runs once
on the copy first; a broken measure stops the run before any agent starts. Four fifths of the
agents build; the rest are the red team, which reproduces each candidate, reads its diff, tries to
break it, and is the only part of the team that accepts a change. A change is accepted only if it
passes your check or beats your number, measured in a clean checkout.

## The goal

On the command line, or in `GOAL.md`: settings in the front matter, the goal in prose.

```markdown
---
score: python3 bench.py
better: lower
protect: bench.py
until: 6h
agents: 12
---

Make the indexer faster on the corpus without changing its output. The tokenizer is the
slow part; we already tried caching and it did not help.
```

| Setting | Meaning |
| --- | --- |
| `score` | a command whose last line is a number; `better: higher` or `lower`; optional `target`, `min-gain` (e.g. `0.02`) |
| `check` | a command that passes (exit 0) or fails; the run ends once a passing version is accepted |
| `protect` | files no change may touch: put your measure here |
| `until` | `90m`, `6h`, `2d`, or an ISO time |
| `agents` | how many agents; a fifth of them are the red team |
| `builder`, `red` | models, e.g. `claude-sonnet-5-5`, `claude-opus-5-5`, `gpt-6.1-sol@high` |
| `dirs` | more folders for the agents, at `/inputs/<name>` (read-only unless `:rw`) |
| `exclude` | paths not copied into the project |
| `gpus` | `all` or `0,1` |
| `cpus`, `ram`, `measure-minutes` | each agent's container, and how long one measurement may take |

Every setting can also be given as `--<setting> <value>`.

Optional machine settings go in `~/.config/prometheus/pswarm.json`, for example
`{"caps": {"claude-oauth-token": 0.75}, "codexCap": 0.9, "owner": "Ada"}`: `caps` is the share of
each login's week a run may use, `owner` the name the agents see.

## When a team pays off

On a task too big for one agent to finish in one go, a team of cheaper agents can beat one
stronger agent on time and cost (4 Sonnet: 10 minutes and $3.93 against one Opus: 72 minutes and
$19.75, on building a SQL engine to SQLite's answers). On a task one agent does in a single turn,
one agent is cheaper.

## Limits

- Inside its container an agent has every permission, and Codex agents reach whatever your Codex
  account has connected. Nothing reaches your folder until you have read the diff and applied it.
- The team's rules are workflow rules for cooperating agents, not a security boundary. The number
  that ends a run comes from pswarm's own copy, outside the agents' reach.
- Turns run on your own subscriptions and count against their limits.

## License

Proprietary: see [LICENSE](LICENSE). pswarm includes the MIT-licensed SharedNet CLI; see
THIRD_PARTY_NOTICES.md.
