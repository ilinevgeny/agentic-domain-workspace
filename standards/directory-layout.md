# Directory Layout

```text
<framework-root>/
├── projects/
│   ├── _registry.yaml
│   └── <project>/
├── tasks/
├── features/
├── global/
├── agents/
├── core/skills/
├── workflows/
├── templates/
├── knowledge/
├── bin/
└── .claude/
    ├── commands/
    ├── hooks/
    └── settings.json
```

Connected projects access the framework through an `.ai` link. Reusable instructions use `.ai/...` from a project or relative paths from the framework root; they do not use machine-specific absolute paths.
