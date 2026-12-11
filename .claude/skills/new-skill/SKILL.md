---
name: new-skill
description: Scaffold a new devops skill in skills/<name>/ and register it in README.md, CLAUDE.md, .claude-plugin/plugin.json and .claude-plugin/marketplace.json. Use when the user runs /new-skill <name>.
disable-model-invocation: true
argument-hint: <skill-name> [one-line description]
---

# Scaffold a new skill

Arguments: `$ARGUMENTS` (first word = skill name in kebab-case, rest = optional
one-line description).

If the name is missing, ask for it. If the description is missing, ask for a
one-line summary, the trigger phrases, and the tags before writing anything.

## Steps

1. **Check the name is free.** Stop if `skills/<name>/` already exists.

2. **Create `skills/<name>/SKILL.md`** with this frontmatter (all keys required,
   `name` must equal the directory name, content in English):

   ```yaml
   ---
   name: <name>
   description: |
     <What the skill does>. Use this skill when the user needs to:
     - <capability>

     Triggers: "<phrase>", "<phrase>"
   version: 0.1.0
   author: ddrugeon
   tags: ["<tag>", "<tag>"]
   ---
   ```

   Follow it with a `# <Title>` heading and sections for capabilities,
   prerequisites, workflow and output format. Use the existing skills in
   `skills/` as style references.

3. **Create `skills/<name>/references/`** only if the skill needs on-demand
   reference docs. Link every reference file from SKILL.md.

4. **Register the skill in all four places**, keeping each in sync:
   - `README.md`: add a row to the "Available skills" table
     (`| [<name>](skills/<name>/SKILL.md) | <description> | 0.1.0 |`), and a
     prerequisites section if the skill needs external tools.
   - `CLAUDE.md`: add a row to the "Available skills" table
     (`| \`<name>\` | 0.1.0 | <short description> |`).
   - `.claude-plugin/plugin.json`: append to `skills[]` with name,
     description, version and tags.
   - `.claude-plugin/marketplace.json`: add any new keywords and tags to the
     plugin entry (no duplicates).

5. **Verify:**

   ```bash
   python3 -m json.tool .claude-plugin/plugin.json > /dev/null
   python3 -m json.tool .claude-plugin/marketplace.json > /dev/null
   markdownlint --config .markdownlint.json README.md CLAUDE.md skills/<name>/**/*.md
   yamllint -d relaxed skills/<name>
   ```

   Then grep for `<name>` in README.md, CLAUDE.md, plugin.json and
   marketplace.json to confirm all four registrations exist.

6. Report the files created and changed. Do not commit.
