<p align="center">
  <img src="assets/readback.svg" width="640" alt="A mumbled request: uhm so the page, the thing at the top, it's like too long, make it shorter but don't make it weird, and the button, I click it and nothing. The agent reads it back: shorten the top section, fix the button. Does that sound right? OK.">
</p>

<h1 align="center">readback</h1>

<p align="center"><b>You mumble. It reads back. You say OK.</b><br>
A one-sentence skill for Claude Code and Codex.</p>

This is all of it:

> Before you change anything, restate in your own words what you think the user's goals are, what problem they're
> trying to solve and what you are assuming, then wait for their OK.

## Get it

**Claude Code**

```
git clone https://github.com/backpropagation6/readback ~/.claude/skills/readback
```

**Codex**

```
git clone https://github.com/backpropagation6/readback ~/.agents/skills/readback
```

Then mumble:

| Claude Code | Codex |
| --- | --- |
| `/readback uhm so the page...` | `$readback uhm so the page...` |

It only runs when you call it. Using something else? Paste the sentence in front of your request.

## A real one

What went in:

```
$readback uhm so the page, the thing at the top, it's like... too long? make it shorter,
but don't, you know, make it weird. and the button, I click it and, nothing
```

What Codex said, before touching a file:

> Here's what I understand you want:
>
> - **Shorten the top section** so it feels less long while keeping it natural and consistent with the rest of the page.
> - **Fix the button** so clicking it performs its intended action.
>
> I'm assuming you mean the main headline or introductory section and its primary button. I'll preserve the existing
> design and tone.
>
> Does that sound right? I'll wait for your OK before making changes.

Claude Code says more: it reads the page first and usually tells you what it would do.

## Good for, not for

- **Good for:** requests you dictated, long tasks, anything you are about to hand to another agent.
- **Not for:** obvious one-liners. It is one extra round.
- **Want a full plan with the code?** That is plan mode.

## Does it really wait?

| | Claude Code | Codex |
| --- | --- | --- |
| Waited, then worked after the OK | 8 of 8 | 8 of 8 |
| Same requests without the skill: went straight to work | 4 of 4 | 4 of 4 |

<details>
<summary>How this was tested</summary>

<br>

26 December 2026, Claude Code 2.1.358 with Opus and Codex 0.180.0 with gpt-6.3-astra. [`evals/run.sh`](evals/run.sh)
sends four small requests, the mumbled one included, in throwaway repos where the agent is allowed to edit files. It
checks that nothing changed before the OK and that something did after it.

It is a small sample on a toy page. It checks the files, not how good the readback is. Personal settings were left
out where the CLI allows it, but some may still have applied: Claude answered English requests in Italian, probably
because of account-level instructions.

Run it with your own login and quota. The number is how many times to repeat the four requests:

```
evals/run.sh codex 2
PLAIN=1 evals/run.sh codex
```

`PLAIN=1` sends the same requests without the skill. Use `claude` for Claude Code.

</details>

<details>
<summary>Other ways to install</summary>

<br>

One copy for both agents, after the Codex command above:

```
mkdir -p ~/.claude/skills
ln -sfn ~/.agents/skills/readback ~/.claude/skills/readback
```

For a single project, copy `SKILL.md` and `agents/` into `.claude/skills/readback/` or `.agents/skills/readback/`
inside it.

`agents/openai.yaml` keeps the skill manual in Codex. Other agents that load `SKILL.md` folders should be able to use
it, but only Claude Code and Codex were tested, and an agent that ignores `disable-model-invocation` may start it on
its own.

</details>

## Credits

Adapted from [`in-your-own-words`](https://github.com/cursor/plugins/blob/dbf49813a39c1a5389c5e28cb8e4c1c2379e2454/pstack/skills/in-your-own-words/SKILL.md)
in pstack, by Lauren Tan. Also one sentence. This one adds the assumptions and the wait.

The name is what pilots do: they
[read a clearance back](https://www.faa.gov/air_traffic/publications/atpubs/aim_html/chap4_section_4.html) to the
controller, who checks it.

[MIT](LICENSE)
