# PROMPTS.md — Curriculum Agent Prompt Reference

All prompts live in `prompts/`. This file documents what each one does, when to use it, and the exact `make` command to run.

---

## `make new-project README=path`

**File:** `prompts/new_project.txt`
**When to use:** Every time you add a new project README to `projetos/`

**What it does:**
1. Reads the README and extracts the project title, stack, problem, solution, and results
2. Appends a structured summary entry to `contexto/projetos_resumo.md`
3. Updates `contexto/habilidades.md` with documented and inferred skills from this project
4. Flags any Level 3+ skill suggestions for your confirmation

**Example:**
```bash
make new-project README=projetos/churn_prediction/README.md
```

---

## `make new-cert CERT=path`

**File:** `prompts/new_cert.txt`
**When to use:** Every time you add a new certification PDF to `certificacoes/pdfs/`

**What it does:**
1. Extracts all text from the PDF
2. Creates a markdown cache at `certificacoes/[cert_name].md`
3. Updates `contexto/habilidades.md` with skills validated by this certification
4. Flags any Level 3+ suggestions

**Example:**
```bash
make new-cert CERT=certificacoes/pdfs/aws_machine_learning_specialty.pdf
```

---

## `make new-experience COMPANY=name PROJECT=name`

**File:** `prompts/new_experience.txt`
**When to use:** Every time you add a new work or personal experience README

**What it does:**
1. Reads the company README (context: sector, size, culture) and the project README
2. Appends a structured entry to `contexto/experiencias_resumo.md` with XYZ bullets
3. Updates `contexto/habilidades.md` with skills from this experience

**Example:**
```bash
make new-experience COMPANY=empresa_x PROJECT=pipeline_rewrite
```

---

## `make update-skills`

**File:** `prompts/update_skills.txt`
**When to use:** When you want to do a full rebuild of `habilidades.md` from all sources at once — useful after adding multiple projects, or when you want to recalibrate levels across everything

**What it does:**
1. Scans all READMEs in `projetos/` and `experiencias/`
2. Scans all `.md` caches in `certificacoes/`
3. Extracts all skills, applies inference rules, deduplicates, aggregates levels
4. Overwrites `contexto/habilidades.md` completely
5. Appends Level 3+ suggestions section if applicable

**Example:**
```bash
make update-skills
```

---

## `make sync-context`

**File:** `prompts/sync_context.txt`
**When to use:** Full resync — rebuilds all three context files from scratch. Use when you've made significant additions across multiple folders, or want to ensure everything is consistent

**What it does:**
1. Rebuilds `contexto/projetos_resumo.md` from all `projetos/` READMEs
2. Rebuilds `contexto/experiencias_resumo.md` from all `experiencias/` READMEs
3. Rebuilds `contexto/habilidades.md` from all sources

**Example:**
```bash
make sync-context
```

---

## `make update-curriculo VAGA="..."`

**File:** `prompts/update_curriculo.txt`
**When to use:** Every time you want to apply for a job

**What it does:**
1. Analyzes the job posting — extracts hard skills (🔴🟡🟢), ATS keywords, seniority, context
2. Maps each requirement against your context files — builds compatibility table with match score
3. Selects the most relevant projects and experiences
4. Generates a full adapted resume using the Google XYZ method
5. Writes output to `output/curriculo_[company]_[date].md`
6. Runs ATS checklist before finishing

**Example:**
```bash
make update-curriculo VAGA="Senior Data Scientist at Nubank. Requirements: Python, Spark, dbt..."
```

For long job descriptions, use a variable:
```bash
VAGA=$(cat vaga.txt) make update-curriculo
```

---

## Recommended Workflow

### Adding new content
```bash
# New portfolio project
cp ~/Downloads/my_project_readme.md projetos/project_name/README.md
make new-project README=projetos/project_name/README.md

# New certification
cp ~/Downloads/cert.pdf certificacoes/pdfs/cert_name.pdf
make new-cert CERT=certificacoes/pdfs/cert_name.pdf

# New work experience
mkdir -p experiencias/company_name/project_name
# write your README.md files
make new-experience COMPANY=company_name PROJECT=project_name
```

### Applying for a job
```bash
# Paste job description directly
make update-curriculo VAGA="paste full job description here"

# Or from a text file
VAGA=$(cat vaga.txt) make update-curriculo

# Output will be at: output/curriculo_[company]_[date].md
```

### Periodic full resync
```bash
# After adding many things at once
make sync-context
```

---

## Editing Prompts

All prompts are plain text files in `prompts/`. Edit them directly to tune behavior.

| If you want to... | Edit this file |
|---|---|
| Change how skills are inferred | `CLAUDE.md` inference rules section |
| Change resume structure | `prompts/update_curriculo.txt` Step 4 |
| Change habilidades.md format | `prompts/update_skills.txt` Step 4 |
| Change project summary format | `prompts/new_project.txt` Step 2 |
| Add a new `make` command | `Makefile` + new file in `prompts/` |
