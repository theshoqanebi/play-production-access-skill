# play-production-access-skill

An Agent Skill for Claude Code, Codex and OpenCode that writes your answers to the Google Play Console
**"Apply for production access"** questionnaire. Google shows this form after the
14-day closed test.

## What it does

1. Finds your app name and package ID in your project (Flutter, Android, React Native
   or Expo), or asks you for them.
2. Asks you three rounds of multiple-choice questions about your closed test: how you
   found testers, what feedback they gave, what you changed, your audience, and why the
   app is ready.
3. Writes `production.md` with answers to all 10 questions in the form. Each answer
   names your app's real features and only states what you selected.
4. Runs `scripts/check-answers.ps1`, which makes sure every answer is
   **300 characters or fewer**, including spaces. Any answer over the limit is
   rewritten before you get the file.

## Install

Clone (or copy) this folder into the skills folder of your tool. The folder name must
be `play-production-access-skill`. Use the global path for all projects, or the project path
(run from the project's root) for one project only.

| Tool | Global (all projects) | Project only |
|---|---|---|
| Claude Code | `~/.claude/skills/` | `.claude/skills/` |
| Codex | `~/.agents/skills/` | `.agents/skills/` |
| OpenCode | `~/.config/opencode/skills/` | `.opencode/skills/` |

OpenCode also reads the Claude Code and Codex folders, so one install in
`~/.claude/skills/` or `~/.agents/skills/` covers it too.

**Claude Code**

```bash
git clone https://github.com/theshoqanebi/play-production-access-skill.git ~/.claude/skills/play-production-access-skill
```

**Codex**

```bash
git clone https://github.com/theshoqanebi/play-production-access-skill.git ~/.agents/skills/play-production-access-skill
```

**OpenCode**

```bash
git clone https://github.com/theshoqanebi/play-production-access-skill.git ~/.config/opencode/skills/play-production-access-skill
```

On Windows, `~` is `C:\Users\<you>`. In PowerShell, write the path as
`"$HOME\.claude\skills\play-production-access-skill"` (or the `.agents` / `.config\opencode`
equivalent).

Start a new session after installing so the tool loads the skill.

## Use

| Tool | Start the skill |
|---|---|
| Claude Code | `/play-production-access-skill` |
| Codex | `$play-production-access-skill` (or pick it from `/skills`) |
| OpenCode | `@play-production-access-skill` |

In all three you can also just ask, for example "help me answer the Play production
access questions", and the skill is picked up from its description. Claude Code shows
the questions as clickable choices; Codex and OpenCode list them in chat and you reply
with the letters.

Read the answers before you paste them into the Play Console, and change anything that
doesn't match what really happened in your test.

## Requirements

- Claude Code, Codex or OpenCode
- PowerShell for the length checker: built into Windows; on macOS/Linux install
  [PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/installing-powershell) (`pwsh`).

## Files

| File | Purpose |
|---|---|
| `SKILL.md` | The skill: questions, answer layout and writing rules |
| `scripts/check-answers.ps1` | Checks all 10 answers exist and each is 300 characters or fewer |
