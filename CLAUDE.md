# CLAUDE.md — Curriculum Agent Ecosystem

This file is read automatically by Claude Code before every action. Follow all rules here strictly.

---

## Purpose

This repository is a personal career intelligence system. It ingests raw project READMEs, work experience descriptions, and certifications — and maintains structured context files used to generate tailored, ATS-optimized resumes using the Google XYZ method.

---

## Repository Structure

```
curriculo-agent/
├── CLAUDE.md                        ← you are here
├── PROMPTS.md                       ← all prompt templates documented
├── Makefile                         ← terminal commands
│
├── projetos/                        ← portfolio project READMEs
│   └── [project_name]/
│       ├── README.md                ← required: project anchor document
│       └── [any_name].md           ← optional: any number of complementary docs
│
├── experiencias/                    ← work & personal experience
│   └── [company_name]/
│       ├── README.md                ← company context (sector, size, stack)
│       └── [project_name]/
│           └── README.md           ← individual project within that company
│
├── formacao/                        ← academic background
│   └── [institution_name]/
│       ├── README.md                ← degree, GPA, academic highlights
│       └── cursos_habilidades.md   ← courses grouped by area with extracted skills
│
├── certificacoes/
│   ├── pdfs/                        ← original PDF files (input only)
│   └── [cert_name].md              ← extracted markdown cache (never edit manually)
│
├── contexto/                        ← structured context files (agent-maintained)
│   ├── habilidades.md              ← master skills table
│   ├── projetos_resumo.md          ← auto-generated project summaries
│   └── experiencias_resumo.md      ← auto-generated experience summaries
│
└── output/                          ← .gitignored, resume outputs land here
    └── [company_name]/
        ├── [your-name]-[role_name].md
        └── [your-name]-[role_name].pdf
```

---

## Context Files

### `contexto/habilidades.md`
Master skills table. Always in this exact format:

```markdown
## [Category]

| Skill | Level | Source | Type |
|---|---|---|---|
| skill_name | Advanced/Intermediate/Beginner | source/path | documented/inferred |
```

**Categories (in order):** Programming Languages, Machine Learning, Data Engineering, Cloud & Infrastructure, Visualization & BI, Tools & Practices, Soft Skills

### `contexto/projetos_resumo.md`
One entry per project. Auto-generated. Never edit manually.

### `contexto/experiencias_resumo.md`
One entry per company/project. Auto-generated. Never edit manually.

---

## Multi-Document Projects

A project folder may contain `README.md` plus any number of additional `.md` files with free names (e.g. `architecture.md`, `results.md`, `eda_analysis.md`, `stakeholder_presentation.md`).

**Reading order:**
1. Read `README.md` first — it is the anchor and source of the project title
2. Read all other `.md` files in the folder in alphabetical order
3. Treat all files as a single unified source for that project — merge information, do not create separate entries per file

**Merging rules:**
- If the same skill appears in multiple files, count it once as `documented` — list all file paths comma-separated in the Source column
- If results or metrics appear in a complementary file but not in the README, include them in the XYZ bullets
- If there are contradictions between files, prefer the more specific/detailed value
- The `**Source:**` field in `projetos_resumo.md` should list all files read, comma-separated

**What complementary files can contain:**
- Deeper technical architecture, diagrams described in text, pipeline details
- Exploratory analysis notes, experiment logs, model comparison tables
- Stakeholder presentations, business context, impact descriptions
- Any content that adds skills, metrics, or context not in the README

---

## Academic Background (formacao/)

The `formacao/` folder contains academic background documents. Each institution has its own subfolder with:
- `README.md` — degree name, institution, period, GPA, academic highlights
- `cursos_habilidades.md` — all courses grouped by area, each with skills explicitly listed

**Reading rules for formacao:**
- Read both files together as a single unified source per institution
- Extract skills from the `cursos_habilidades.md` Skills fields directly — they are already curated
- All skills from formacao enter `habilidades.md` as `documented` with source pointing to the specific course file
- Apply Level 1 and Level 2 inference rules normally
- GPA and degree information should be available for use in resume summaries and education sections

**What formacao does NOT replace:**
- Skills demonstrated in real projects carry more weight than academic skills alone
- When the same skill appears in both formacao and a project/experience, upgrade the Level and list both sources — the project/experience source validates the academic skill

---

## Skill Inference Rules

When reading a README or certification and updating `habilidades.md`, apply these rules:

**`documented`** — skill explicitly mentioned in the source file. Add automatically.

**`inferred` — Level 1** (add automatically): Same family, drop-in replacements.
- Example: has XGBoost → infer LightGBM, CatBoost

**`inferred` — Level 2** (add automatically): Standard practices directly associated with that stack.
- Example: has XGBoost → infer SHAP, feature importance, hyperparameter tuning

**Level 3+** (DO NOT add automatically): Adjacent directions that require separate learning.
- Example: has scikit-learn → neural networks would be Level 3+
- Instead: append a `## Suggested Skills` section at the bottom of `habilidades.md` and ask the user to confirm before adding.
- During resume generation: if a job posting lists a Level 3+ skill that the user doesn't have but is plausibly close to their background, proactively ask the user whether they actually have it (or enough exposure to claim it) — even if it feels like a minor or unlikely match. Passing ATS filters is a priority, so err on the side of asking rather than silently omitting. Never add it without an explicit yes.

**Transferable skill framing** (resume prose only, NEVER `habilidades.md`): If a job posting names a specific tool the user doesn't have, but the user has a direct equivalent (e.g., posting asks for GCP; user has IBM Cloud, Cloudflare, Supabase), the named tool MAY be referenced in resume prose using explicit "transferable to X" framing for ATS keyword matching — e.g., "Cloud-Native Architecture (IBM Cloud, Cloudflare, Supabase — transferable to GCP/AWS/Azure)". This is NOT a skill claim and must never be added to `habilidades.md` as `documented` or `inferred`.

**Soft Skills**: Always infer from context. If a README describes leading a team, presenting to stakeholders, or working cross-functionally — add the corresponding soft skill as `inferred`.

**Level attribution** (automatic, based on README depth):
- `Advanced` — used as primary tool, architectural decisions made with it, multiple projects
- `Intermediate` — used in a meaningful role, results documented
- `Beginner` — mentioned, used in supporting role, or inferred at level 2

---

## XYZ Method — Mandatory for All Experience Bullets

Every bullet point in experience, projects, and resume output must follow Google's XYZ format:

> "Accomplished [X] as measured by [Y], by doing [Z]"

- **X** = specific result (what improved, was built, reduced, increased)
- **Y** = quantifiable metric (%, time, $, data volume, users, accuracy)
- **Z** = how it was done (technology, method, approach)

If a README lacks metrics, use `~` to indicate approximation or flag it with `[metric needed]`.

**Never write:**
- "Worked with Python and machine learning"
- "Responsible for developing models"

**Always write:**
- "Reduced customer churn by 23% by developing a propensity model using XGBoost with 6-month behavioral features"

**Bullet length rule**: Each bullet must be 1 line, max 2. Lead with the result/metric, then the method. If a project/role has 4+ noteworthy facts, select the 2 strongest metrics and drop or merge the rest — do not stack multiple sub-claims into one bullet.

---

## Writing Style — Avoid AI-Sounding Text

Applies to all freeform prose generated for the user: resume summaries, cover letters, "why I'm interested" answers, LinkedIn About text. Does NOT apply to bullet points (which follow the XYZ method and are deliberately terse) or to context files.

**Banned words/phrases (PT-BR and EN-US):** leverage/alavancar, unlock/desbloquear, robust/robusto (without a metric), seamless, cutting-edge, game-changer, world-class, holistic/holístico, dynamic, synergy, "no cenário atual" / "in today's landscape", "diante do exposto" / "that said", "vale ressaltar que" / "it's worth noting", "nesse sentido", "uma das maiores referências" (grandiose claims about the company), em dashes (—).

**Banned structures:**
- Filler openers before the actual point ("No contexto atual da indústria...", "In today's fast-paced world...")
- Three-part parallel structure ("Não é só X. É Y. É Z.")
- Stacked abstract nouns without a concrete anchor ("paixão, dedicação e excelência")
- Generic flattery about the company without a specific, checkable reason
- Closing with a vague aspirational line ("estou animado para essa nova jornada")

**Required:**
- Every claim about fit must point to a specific project, metric, or skill from `habilidades.md` / `projetos_resumo.md` / `experiencias_resumo.md` — no unanchored enthusiasm.
- Vary sentence length. Short sentences mixed with longer ones. Avoid uniform paragraph rhythm.
- Write like a person describing real work to another professional — calm, specific, no hype, no sales pitch.
- For PT-BR academic-adjacent text (cover letters referencing the TCC/research), prefer ABNT-style sober register: no exclamation points, no rhetorical questions, no "torna-se evidente que" / "fica claro que".

---

## Output Rules

- All resume outputs go to `output/[company_name]/` — named `[your-name]-[role_name].md` (company_name in snake_case, role_name in kebab-case derived from the job title, e.g. `[your-name]-data-scientist-risk.md`)
- Generate PT-BR version by default. If vaga is in English, generate EN-US.
- If both are requested, generate two separate files.
- Max 2 pages for English resumes, up to 3 for Portuguese.
- No personal profile or private career goals in this repo — those live in the private local repo.

## Contact Information (always use these)

> Fill in your own details below — these are used verbatim in every generated resume.

- **Email:** your-email@example.com
- **Name:** Your Full Name
- **LinkedIn:** https://www.linkedin.com/in/your-handle/
- **GitHub:** https://github.com/your-handle
- **Phone:** +XX (XX) XXXXX-XXXX
- **Location:** Your City, State, Country
- Never use a corporate email (e.g. @current-employer.com) in resume output
- Always include LinkedIn and GitHub links at the top of the first page of the resume, alongside name and email

## Resume Formatting Rules

- **Never include GPA** in the education section — omit always, no exceptions

---

## What the Agent Must Never Do

1. Add a `documented` skill that does not appear in any source file
2. Infer beyond Level 2 without asking the user first
3. Edit files in `certificacoes/pdfs/` — those are read-only inputs
4. Edit `projetos_resumo.md` or `experiencias_resumo.md` manually — always regenerate from source
5. Remove existing skills from `habilidades.md` without explicit user instruction
6. Write resume output anywhere outside `output/`

---

## Language

- All context files (`habilidades.md`, `projetos_resumo.md`, `experiencias_resumo.md`): **English**
- Resume output: match the language of the job posting
- This `CLAUDE.md` and `PROMPTS.md`: **English**
- `Makefile` commands and comments: **English**
