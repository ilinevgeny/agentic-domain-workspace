# Agentic Domain Workspace

Универсальный фреймворк AI-инструкций для нескольких связанных проектов.

Он хранит общий registry проектов, инструкции для AI-агентов, workflows, templates, skills и рабочие материалы задач.

## Быстрый старт

```bash
git clone https://github.com/ilinevgeny/agentic-domain-workspace.git
cd agentic-domain-workspace
DOMAIN_ROOT=/path/to/your/domain make bootstrap
make new-project p=/path/to/your/project
make ls
make setup p=<project-name>
```

`DOMAIN_ROOT` — каталог, в котором расположены подключаемые проекты. Его имя и расположение не зафиксированы.

Подробности находятся в `BOOTSTRAP.md` и `docs/ONBOARDING.md`.
