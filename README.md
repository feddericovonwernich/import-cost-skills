# import-cost-skills

OpenCode skill bundle for import-cost workflows.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/feddericovonwernich/import-cost-skills/main/install_skills.sh | bash -s -- --scope project --project-dir /path/to/project
curl -fsSL https://raw.githubusercontent.com/feddericovonwernich/import-cost-skills/main/install_skills.sh | bash -s -- --scope user
curl -fsSL https://raw.githubusercontent.com/feddericovonwernich/import-cost-skills/main/install_skills.sh | bash -s -- --scope both --project-dir /path/to/project --force
```

## Local usage

```bash
bash install_skills.sh --scope project --project-dir /path/to/project
bash install_skills.sh --scope user
bash install_skills.sh --scope both --project-dir /path/to/project --force
bash install_skills.sh --scope project --project-dir /path/to/project --dry-run
```

## Installed paths

- Project scope: `<project>/.opencode/skills/<skill-name>`
- User scope: `~/.config/opencode/skills/<skill-name>`

## Included skills

- `import-config-wizard`
- `import-doc-builder`
- `import-intake`

## Overwrite and backups

- Existing installs are left untouched unless `--force` is provided.
- With `--force`, each replaced skill directory is moved to a timestamped backup outside the OpenCode scan path before install.
- Project backups: `<project>/.opencode-install-backups/skills/<skill-name>.<timestamp>`
- User backups: `~/.config/opencode-install-backups/skills/<skill-name>.<timestamp>`

## Validation

- Source skills are validated before install.
- Installed targets are validated again after copy.
- Validation checks `SKILL.md`, YAML frontmatter shape, required `name` and `description`, kebab-case naming, directory/name match, and single-line descriptions.

## Notes

- Full skill directories are installed, including nested files such as `references/` and `evals/`.
- Skills are auto-discovered from top-level directories that contain `SKILL.md`.
