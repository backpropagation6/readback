# readback

An agent skill in one sentence:

> Before you change anything, restate in your own words what you think the user's goals are, what problem they're
> trying to solve and what you are assuming, then wait for their OK.

The name comes from aviation. A pilot repeats the key parts of a clearance to the controller, who checks that
they are right. The FAA calls it
[a means of mutual verification](https://www.faa.gov/air_traffic/publications/atpubs/aim_html/chap4_section_4.html)
(AIM 4-4-7, read on 26 December 2026).

## What it looks like

```
> $readback make the homepage copy shorter

You want shorter homepage copy so visitors can understand the offering faster and find the next step more easily.

I'm assuming I should
- Cut repetition and unnecessary wording.
- Preserve the core message, brand voice, and calls to action.
- Keep the existing design and layout unchanged.

Does that sound right? I'll wait for your OK before editing.
```

That is Codex, word for word, on the sample page in [`evals/run.sh`](evals/run.sh). In the same tests Claude Code
wrote more: it read the page first and usually added what it would do. Codex answered from the request alone.

If you want a full plan with the code, use plan mode instead.

## Use

| Agent | Type |
| --- | --- |
| Claude Code | `/readback <request>` |
| Codex | `$readback <request>` |

It is meant for requests you dictated in a hurry, long tasks, and anything you are about to hand to another
agent. When the request is obvious, it is only an extra round.

## Install

Codex:

```
git clone https://github.com/backpropagation6/readback ~/.agents/skills/readback
```

Claude Code, from the same copy:

```
mkdir -p ~/.claude/skills
ln -sfn ~/.agents/skills/readback ~/.claude/skills/readback
```

If you only use Claude Code, clone straight into `~/.claude/skills/readback`.

For a single project, copy `SKILL.md` and `agents/` into `.claude/skills/readback/` or `.agents/skills/readback/`
inside it.

The whole skill is [`SKILL.md`](SKILL.md); `agents/openai.yaml` keeps it manual in Codex. Other agents that load
`SKILL.md` folders should be able to use it, but only Claude Code and Codex were tested, and an agent that ignores
`disable-model-invocation` may start it on its own.

No skill support? Paste the sentence into the chat, before your request.

## Does it really stop?

[`evals/run.sh`](evals/run.sh) sends three small requests in throwaway repos where the agent is allowed to edit
files. It checks that nothing changed before the OK, and that something did after it.

| 26 December 2026 | Claude Code 2.1.358, Opus | Codex 0.180.0, gpt-6.3-astra |
| --- | --- | --- |
| Stopped, then worked after the OK | 6 of 6 | 6 of 6 |
| Same requests without invoking the skill: went ahead | 3 of 3 | 3 of 3 |

Small samples on toy requests. The script checks the files, not the quality of the readback: the numbers show that
the stop holds here, not that your agent will understand you better. Personal settings were left out where the CLI
allows it, but some may still have applied: Claude answered English requests in Italian, probably because of
account-level instructions.

Run it yourself, with your own login and quota:

```
evals/run.sh codex 2
PLAIN=1 evals/run.sh codex
```

The number is how many times to repeat the three requests. `PLAIN=1` checks that the skill does not
start on its own. Use `claude` for Claude Code.

## Credits

Adapted from [`in-your-own-words`](https://github.com/cursor/plugins/blob/dbf49813a39c1a5389c5e28cb8e4c1c2379e2454/pstack/skills/in-your-own-words/SKILL.md)
in pstack by Lauren Tan (MIT). The original is one sentence. So is this one: it adds the assumptions and the wait.

MIT licensed.
