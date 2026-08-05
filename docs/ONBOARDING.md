# Onboarding

## 1. Choose a domain root

A domain root is any directory containing the framework and the projects it manages.

```bash
export DOMAIN_ROOT=/path/to/domain
```

## 2. Bootstrap the framework

```bash
make bootstrap
```

## 3. Register a project

```bash
make new-project p=/path/to/project
```

Review the generated files under `projects/<project>/`, then run:

```bash
make setup p=<project-name>
```

## 4. Verify

```bash
make ls
make status
```

Project-specific commands and rules belong in `projects/<project>/`. Shared framework instructions must remain independent of the domain and local filesystem layout.
