# Curriculum Agent

A personal career intelligence system powered by Claude Code. Ingests project READMEs, work experience descriptions, and certifications — maintains structured context files — and generates tailored, ATS-optimized resumes using the Google XYZ method.

---

## Setup

### 1. Install Claude Code
```powershell
# Windows PowerShell
irm https://claude.ai/install.ps1 | iex
```
Add `C:\Users\<YourName>\.local\bin` to your PATH if prompted. Verify with `claude doctor`.

On macOS/Linux, follow the [Claude Code install guide](https://docs.anthropic.com/claude-code).

### 2. Clone this repository
```bash
git clone <this-repo-url>
cd curriculo-agent
```

### 3. Fill in your contact information
Edit the **Contact Information** section in `CLAUDE.md` with your name, email, LinkedIn, GitHub, phone, and location.

### 4. (Optional) Set up the PDF export environment
```bash
make venv
```
This creates `.venv/` and installs `requirements.txt`, needed for `make export-pdf`.

### 5. Open Claude Code in the project folder
```bash
claude
```
`CLAUDE.md` is read automatically — no extra setup needed. Verify it worked by asking:
```
Read CLAUDE.md and give me a summary of this ecosystem
```

---

## Quick Start

```bash
# Add your academic background
make new-formacao INSTITUTION=institution_name

# Add a portfolio project
make new-project README=projetos/my_project/README.md

# Add a certification
make new-cert CERT=certificacoes/pdfs/my_cert.pdf

# Add a work experience
make new-experience COMPANY=company_name PROJECT=project_name

# Rebuild all skills from everything
make update-skills

# Rebuild project/experience summaries from everything
make sync-context

# Generate a tailored resume (also exports a PDF automatically)
make update-curriculo VAGA="paste full job description here"
```

Use `experiencias/example_company/`, `projetos/example_project/`, and `formacao/example_institution/` as templates for your own folders.

---

## Structure

```
curriculo-agent/
├── CLAUDE.md               ← ecosystem rules (read by Claude Code automatically)
├── PROMPTS.md              ← prompt documentation and workflow guide
├── Makefile                ← all terminal commands
├── prompts/                ← raw prompt files used by make commands
├── projetos/                ← portfolio project READMEs
├── experiencias/            ← work and personal experience READMEs
├── formacao/                ← academic background (degree, courses, skills)
├── certificacoes/           ← certification PDFs + extracted markdown caches
├── contexto/                ← auto-generated context files (agent-maintained)
│   ├── habilidades.md
│   ├── projetos_resumo.md
│   └── experiencias_resumo.md
├── scripts/                 ← md_to_pdf.py and other helper scripts
└── output/                  ← .gitignored — tailored resumes (.md + .pdf) land here
```

---

## How It Works

1. **You feed raw documents** — project READMEs, experience descriptions, academic courses, cert PDFs
2. **The agent extracts and infers** — skills (documented + inferred up to Level 2), XYZ bullets, keywords
3. **Context files stay updated** — `habilidades.md`, `projetos_resumo.md`, `experiencias_resumo.md`
4. **You paste a job description** — the agent maps compatibility, selects best-fit content, generates resume, asks about Level 3+ skill gaps that could help pass ATS filters
5. **Output lands in `output/[company_name]/`** — `.md` and `.pdf`, never committed to git, stays local

### Adding new content (day to day)

| When | What to do |
|---|---|
| Finished a new project | Add `projetos/project_name/README.md`, then `make new-project README=projetos/project_name/README.md` |
| Started or left a job | Add `experiencias/company_name/`, then `make new-experience COMPANY=company_name PROJECT=project_name` |
| Got a new certification | Add PDF to `certificacoes/pdfs/`, then `make new-cert CERT=certificacoes/pdfs/cert_name.pdf` |
| Completed a new semester | Update `formacao/institution_name/cursos_habilidades.md`, then `make new-formacao INSTITUTION=institution_name` |
| Added many things at once | `make sync-context` and `make update-skills` |
| Want to confirm a suggested skill | Open `contexto/habilidades.md`, move it from `## Suggested Skills` to the correct table |

### After a resume is generated, you can also ask:
- "Generate the English (or Portuguese) version of this resume"
- "Write a cover letter for this role at [company]"
- "Write a LinkedIn About section optimized for this type of role"

---

## Requirements

- [Claude Code](https://docs.anthropic.com/claude-code) installed and authenticated
- `make` (available on macOS and Linux by default)
- Python 3.10+ (only needed for `make export-pdf` / `make venv`)

---

## Full Documentation

See `PROMPTS.md` for all commands, examples, and workflow guide.
See `CLAUDE.md` for inference rules, XYZ method spec, writing style rules, and output conventions.
