# Jira and Confluence Formatting Reference

This is an optional reference for projects that use Atlassian Wiki Markup. It is not a domain-wide default.

Before writing Jira or Confluence content, use the language and editor format declared by the connected project's instructions. If they are not declared, inspect the target instance instead of assuming English or a particular markup format.

---

## Atlassian Wiki Markup Syntax

The examples below apply only when the target Jira or Confluence editor accepts Wiki Markup rather than Markdown or rich text.

| Element | Markdown | Wiki Markup |
|---------|----------|-------------|
| Heading | `## H2` | `h2. H2` |
| Bold | `**bold**` | `*bold*` |
| Bullet list | `- item` | `* item` |
| Numbered list | `1. item` | `# item` |
| Code inline | `` `code` `` | `{{code}}` |
| Code block | ``` | `{code}..{code}` |
| Link | `[text](url)` | `[text\|url]` |

---

## Headings

```
h1. Main Title (rarely used)
h2. Section Heading
h3. Subsection
h4. Minor heading
```

**Rules:**
- Use `h2.` for main sections (Objective, Background, Summary)
- Use `h3.` for subsections (Priority 1, Priority 2)
- **Always add blank line after heading** before content

**Example:**
```
h2. Objective

This task implements the new payment flow.

h2. Background

Current implementation has performance issues.
```

---

## Lists

### Bullet Lists

```
* Item 1
* Item 2
** Nested item
** Another nested
* Item 3
```

### Numbered Lists

```
# Step 1
# Step 2
## Sub-step 2.1
## Sub-step 2.2
# Step 3
```

**Rules:**
- Use `*` for bullets, `**` for nested
- Use `#` for numbered, `##` for nested
- Group related items logically
- Keep items concise and parallel

---

## Issue Links

**ALWAYS use plain text for issue keys:**

```
✅ CORRECT: See PROJ-12345 for details
✅ CORRECT: Related to PROJ-12345, PROJ-12346

❌ WRONG: See {PROJ-12345} for details
❌ WRONG: [PROJ-12345]
```

Jira automatically converts plain issue keys to clickable links.

---

## External Links

### Format

```
[Display Text|https://example.com/path]
```

### Examples

```
[MR #123|https://gitlab.example.com/project/-/merge_requests/123]
[Documentation|https://confluence.example.com/display/DOC/Page]
[API Reference|https://api.example.com/docs]
```

### Merge Request Links

```
Changes available in MR: [MR #123|https://gitlab.example.com/.../merge_requests/123]
```

Or plain URL with context:
```
Changes are available in MR: https://gitlab.example.com/.../merge_requests/123
```

---

## Code

### Inline Code

```
Use {{filename.ts}} for the implementation.
The function {{calculateTotal()}} handles this.
Path: {{src/services/payment.ts}}
```

### Code Blocks

Without syntax highlighting:
```
{code}
const x = 1;
{code}
```

With syntax highlighting:
```
{code:typescript}
const total: number = calculateTotal(items);
{code}
```

```
{code:sql}
SELECT * FROM orders WHERE status = 'pending';
{code}
```

Supported languages: `typescript`, `javascript`, `php`, `sql`, `bash`, `json`, `yaml`, etc.

---

## Tables

```
||Header 1||Header 2||Header 3||
|Cell 1|Cell 2|Cell 3|
|Cell 4|Cell 5|Cell 6|
```

**Example:**
```
||File||Status||Notes||
|src/payment.ts|Updated|Added validation|
|tests/payment.test.ts|Created|New test file|
```

---

## Panels and Blocks

### Info Panel

```
{info}
This is informational content.
{info}
```

### Warning Panel

```
{warning}
This action cannot be undone!
{warning}
```

### Note Panel

```
{note}
Remember to update documentation.
{note}
```

### Custom Panel

```
{panel:title=Important|borderStyle=solid}
Critical information here.
{panel}
```

---

## Comment Structure

### Standard Format

```
h2. Summary

Brief overview of what was done (1-2 sentences).

h3. Deliverables

* Completed item 1
* Completed item 2
* Completed item 3

h3. Notes

Additional context or considerations.

h3. Links

* [MR #123|https://gitlab.example.com/.../merge_requests/123]
* [Documentation|https://confluence.example.com/...]
```

### Keep Comments Concise

**Good (scannable):**
```
h2. Task Completed

Implemented payment validation with error handling.

h3. Changes

* Added {{PaymentValidator}} class
* Updated {{PaymentService}} to use validator
* Added unit tests (95% coverage)

h3. MR

[MR #456|https://gitlab.example.com/.../merge_requests/456]
```

**Avoid (too verbose):**
- Don't list every single file changed
- Don't duplicate MR description
- Don't use `{code}` blocks inside list items (breaks formatting)

---

## Common Mistakes

### Issue Links

```
❌ {PROJ-12345}     — Don't use curly braces
❌ [PROJ-12345]     — Don't use brackets
✅ PROJ-12345       — Plain text, auto-linked
```

### Lists After API Response

Jira API may convert `#` to `h1.` and `**` to `__` in responses.
**Always send `#` and `**`** — web interface displays correctly.

```
❌ h1. Step 1       — Don't use h1 for numbered lists
✅ # Step 1         — Correct

❌ __ Nested item   — Don't use underscores
✅ ** Nested item   — Correct
```

### Spacing

```
❌ h2. SectionContent here    — Missing blank line
✅ h2. Section

Content here                   — Blank line after heading
```

---

## Task Description Template

```
h2. Objective

{Brief description of what this task accomplishes}

h2. Background

{Context and motivation for this task}

h2. Requirements

* Requirement 1
* Requirement 2
* Requirement 3

h2. Acceptance Criteria

* [ ] Criterion 1
* [ ] Criterion 2
* [ ] Criterion 3

h2. Technical Notes

{Implementation details, constraints, dependencies}
```

---

## Quick Reference

| Element | Syntax |
|---------|--------|
| Heading 2 | `h2. Title` |
| Heading 3 | `h3. Title` |
| Bullet | `* item` |
| Nested bullet | `** item` |
| Numbered | `# item` |
| Nested numbered | `## item` |
| Bold | `*text*` |
| Italic | `_text_` |
| Code inline | `{{code}}` |
| Code block | `{code}...{code}` |
| Link | `[text\|url]` |
| Issue link | `PROJ-123` (plain) |
| Table header | `\|\|H1\|\|H2\|\|` |
| Table row | `\|C1\|C2\|` |
| Info | `{info}...{info}` |
| Warning | `{warning}...{warning}` |
