---
name: play-production-access-skill
description: Build answers for the Google Play Console "Apply for production access" questionnaire (shown after the 14-day closed test). The user answers multiple-choice questions, then the skill writes a production.md with all 10 answers, each strictly 300 characters or fewer. Use when the user mentions production access, the closed-test questionnaire, "apply for production", passing the Play Console review after closed testing, or types /play-production-access-skill.
---

# Play production access answers

Ask the user multiple-choice questions, then write a Markdown file that answers the
Google Play production access questionnaire. **Every answer must be 300 characters or fewer.**
This limit is strict: run the checker before you deliver, and never exceed it.

## Step 1: Get the app basics

1. Look for the app name and package ID in the working directory before asking:
   - Flutter/Android: `android/app/build.gradle` or `build.gradle.kts` (`applicationId`),
     `AndroidManifest.xml` (`android:label`), `pubspec.yaml` (`name`, `description`).
   - React Native/Expo: `app.json` / `app.config.js` (`android.package`, `name`).
   - If the codebase is there, read the main screens/features briefly so the options in
     Step 2 match what the app really does.
2. If you can't find the name or package, ask the user to type them in one short message.
   The Play URL is `https://play.google.com/store/apps/details?id=<package>`.

## Step 2: Ask the MCQ rounds

Use the agent's multiple-choice question tool if it has one (in Claude Code:
`AskUserQuestion`, max 4 questions per call, 2 to 4 options each, "Other" added
automatically). If there is no such tool (e.g. Codex, OpenCode), post each round in chat
as numbered questions with lettered options, tell the user they can pick several where
the table says *Multi: yes* or write their own answer, and wait for the reply.
Run three rounds. Where a question says *tailor*, write the options from
what you learned about the app in Step 1 instead of the generic ones shown.

**Round 1: testing**
| Header | Question | Options | Multi |
|---|---|---|---|
| Recruiting | How did you recruit testers for your closed test? | Paid testing provider · Friends and family · Target users / online communities · Colleagues or clients | yes |
| Ease | How easy was it to recruit testers? | Very easy · Easy · Neither easy nor difficult · Difficult | no |
| Engagement | How engaged were testers during the test? | Very active, daily use and frequent feedback · Active, regular use and some feedback · Moderate, occasional use · Low, little feedback | no |
| Collection | How did you collect feedback? | Surveys / forms · Direct messages, email or chat groups · Play Console private feedback · In-app feedback or analytics | yes |

**Round 2: feedback and changes** (*tailor* these to the app)
| Header | Question | Options | Multi |
|---|---|---|---|
| Feedback | What did testers report or ask for? | UI/UX and onboarding issues · Bugs, crashes or slow screens · Missing features (e.g. dark mode, languages, sign-in options) · Store listing, screenshots, description | yes |
| Changes | Which changes did you actually make after the test? | Fixed reported bugs and crashes · Improved UI and onboarding · Added requested features · Improved store listing and screenshots | yes |
| Installs | How many installs do you expect in the first year? | 0 - 10K · 10K - 100K · 100K - 1M · More than 1M | no |
| Previous | Has this app been rejected for production access before? | No, this is the first application · Yes, rejected once or more | no |

After Round 2, if the user picked "Added requested features" or similar broad options,
ask them in one line to name the specific features, so the answers are concrete.

**Round 3: audience and value** (*tailor* all options to the app)
| Header | Question | Options | Multi |
|---|---|---|---|
| Audience | Who is the app for? | 3 to 4 specific user groups that fit the app | yes |
| Value | What is the main value the app gives users? | 3 to 4 value statements based on the app's features | yes |
| Ready | Why do you think the app is ready for production? | Stable, no crashes in the last test builds · All key feedback addressed · Tested on many devices and Android versions · Full test period completed with the required testers | yes |

## Step 3: Write the answers

Write the file (default `production.md` in the working directory; ask before overwriting a
non-empty file) using exactly this layout:

```markdown
# Production Access Questionnaire

**App Name:** <name>
**App URL:** [<url>](<url>)

---

## 1) How did you recruit users for your closed test? For example, did you ask friends and family, or use a paid testing provider?

<answer>

---

## 2) How easy was it to recruit testers for your app?

**Answer:** <choice>

---

## 3) Describe the engagement you received from testers during your closed test

## 4) Provide a summary of the feedback that you received from testers. Include how you collected the feedback.

## 5) Who is the intended audience for your app?

## 6) Describe how your app provides value to the users.

## 7) How many installs do you expect your app to have in your first year?

## 8) What changes did you make to your app based on what you learned during your closed test?

## 9) How did you decide that your app is ready for production?

## 10) What did you do differently this time?
```

Each section is the heading, a blank line, the answer, a blank line, and `---`.
Question 7 uses `**Answer:** <choice>` like question 2.

Writing rules:
- **300 characters max per answer, spaces and punctuation included.** Aim for 220 to 290
  characters so the answer is full but safe.
- One paragraph per answer, plain sentences, first person plural ("We ..."). No bullet
  lists, no line breaks inside an answer, no emojis.
- Be specific: name the app, its real features, the real feedback and real changes.
  Google rejects vague, generic answers.
- Only state what the user selected or told you. Never invent features, tester numbers,
  or changes they didn't make.
- Keep questions 4 and 8 consistent: every change in 8 should come from feedback in 4.
- Question 10: if this is the first application, say what was done carefully in this
  closed test (structured feedback, iterations, fixes) rather than comparing to a
  rejection that didn't happen.

## Step 4: Check the limit (required)

Run the checker on the file. `<skill-dir>` is this skill's base directory (the folder
that holds this SKILL.md). On macOS/Linux use `pwsh` instead of `powershell`.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<skill-dir>/scripts/check-answers.ps1" -Path production.md
```

It prints each answer's character count and exits with code 1 if any answer is over 300
or a question is missing. If it fails, shorten those answers and run it again. Don't
deliver until it passes.

## Step 5: Report

Tell the user where the file is, list the character count of each answer (from the
checker), and remind them to edit any answer that doesn't match what really happened in
their test.
