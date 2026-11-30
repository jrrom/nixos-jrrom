---
name: writing-skills
description: How to write, split and improve skills (SKILL.md and topic files). Use when creating, changing or reading any skill.
---

# Writing skills

## How skills load

- Location: `<skills-dir>/<name>/SKILL.md`. The name must be exactly `SKILL.md`; `SKILLS.md`
  is ignored.
- Frontmatter: `name` (kebab-case, same as the folder) and `description` (what it covers and
  when to use it, one or two sentences).
- The AI always sees every `description`, reads `SKILL.md` only when the skill is used, and reads
  other files in the folder only when `SKILL.md` points to them.
- Skills are loaded when a session starts; changes show up in the next session.

## Shape

- `SKILL.md` is an index: a few core lines, then a table of topic files with one line each on
  what they hold. Link them by relative path (`faces.md`).
- One topic per file, small enough to read whole. Split a file when it covers two topics.
- Other skills are referenced by name (`emacs`, `faces.md` of `emacs`), never copied.

## Case logs

- A skill may have one `cases.md`, created with its first solved case and listed in the index.
- Each case: `## <symptom> [tag, tag]`, then symptom, cause, fix, how it was found, sources;
  at most ~10 lines. Tags are the packages, modes and areas involved.
- Find cases by grepping headings (`grep -n '^## .*eglot' cases.md`), then read only that section.
- Distill: move general facts from a case into the topic file they belong to, then shorten or
  delete the case. Keep the file under ~150 lines.

## Separation of powers

- A repo's skill (e.g. `nixos-jrrom`) holds every rule about how the AI works there, plus the
  map of which skill owns what.
- Subject skills (`nix`, `emacs`, …) hold only knowledge of their subject.
- Every fact has exactly one home. Before adding one, check the map; move it if it's in the
  wrong place.

## Content

- Concise and precise: facts, commands and rules. No filler or motivation, and nothing the AI
  already knows in general.
- One sentence per point. Prefer lists and small tables to paragraphs.
- Only what is true and checked: read the source or run it first, and name real files,
  commands and options. Remove anything that turns out to be wrong.

## Self-improving

- Skills are never finished. When you use one and find something wrong, missing, outdated or
  bloated, improve it, following the rules above.
- When you open an old skill file, bring it up to the current rules (shape, separation,
  conciseness), and update this skill when you learn something new about writing skills.
