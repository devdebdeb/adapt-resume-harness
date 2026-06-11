# Curriculum Agent — Makefile
# Usage: make <command> [ARGS]
# Requires: Claude Code installed and authenticated

.PHONY: help new-project new-cert new-experience update-skills update-curriculo sync-context export-pdf venv

# Python venv interpreter (created via `make venv`)
PYTHON := .venv/Scripts/python.exe

# ── Default ────────────────────────────────────────────────────────────────────

help:
	@echo ""
	@echo "  Curriculum Agent Commands"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo "  make new-formacao   INSTITUTION=puc_sp"
	@echo "      Read formacao README and courses file, update habilidades.md"
	@echo ""
	@echo "  make new-project    README=projetos/name/README.md"
	@echo "      Read a project README and create its summary entry"
	@echo ""
	@echo "  make new-cert       CERT=certificacoes/pdfs/cert.pdf"
	@echo "      Extract cert PDF to markdown cache and infer skills"
	@echo ""
	@echo "  make new-experience COMPANY=company_name PROJECT=project_name"
	@echo "      Read experience README and update experiencias_resumo.md"
	@echo ""
	@echo "  make update-skills"
	@echo "      Read all projetos/, experiencias/ and certificacoes/ and rebuild habilidades.md"
	@echo ""
	@echo "  make sync-context"
	@echo "      Rebuild projetos_resumo.md and experiencias_resumo.md from all sources"
	@echo ""
	@echo "  make update-curriculo VAGA='job description text here'"
	@echo "      Analyze vaga, map compatibility, generate adapted resume in output/"
	@echo ""
	@echo "  make export-pdf MD=output/company_name/your-name-role-name.md"
	@echo "      Convert a resume .md to a clean, ATS-friendly PDF (saved alongside the .md)"
	@echo ""
	@echo "  make venv"
	@echo "      Create .venv and install requirements.txt (needed for export-pdf)"
	@echo "  ─────────────────────────────────────────────────────────────"
	@echo ""

# ── Ingest academic background ─────────────────────────────────────────────────

new-formacao:
ifndef INSTITUTION
	$(error INSTITUTION is required. Usage: make new-formacao INSTITUTION=puc_sp)
endif
	@echo "🎓 Reading academic background: $(INSTITUTION)"
	@claude "$$(sed 's|{{INSTITUTION}}|$(INSTITUTION)|g' prompts/new_formacao.txt)"

# ── Ingest new portfolio project ───────────────────────────────────────────────

new-project:
ifndef README
	$(error README is required. Usage: make new-project README=projetos/name/README.md)
endif
	@echo "📂 Reading project README: $(README)"
	@claude "$$(sed 's|{{README}}|$(README)|g' prompts/new_project.txt)"

# ── Ingest new certification ───────────────────────────────────────────────────

new-cert:
ifndef CERT
	$(error CERT is required. Usage: make new-cert CERT=certificacoes/pdfs/cert.pdf)
endif
	@echo "📜 Processing certification: $(CERT)"
	@claude "$$(sed 's|{{CERT}}|$(CERT)|g' prompts/new_cert.txt)"

# ── Ingest new work/personal experience ────────────────────────────────────────

new-experience:
ifndef COMPANY
	$(error COMPANY is required. Usage: make new-experience COMPANY=company_name PROJECT=project_name)
endif
ifndef PROJECT
	$(error PROJECT is required. Usage: make new-experience COMPANY=company_name PROJECT=project_name)
endif
	@echo "🏢 Reading experience: $(COMPANY)/$(PROJECT)"
	@claude "$$(sed -e 's|{{COMPANY}}|$(COMPANY)|g' -e 's|{{PROJECT}}|$(PROJECT)|g' prompts/new_experience.txt)"

# ── Rebuild full habilidades.md from all sources ───────────────────────────────

update-skills:
	@echo "🔄 Rebuilding habilidades.md from all sources..."
	@claude "$$(cat prompts/update_skills.txt)"

# ── Rebuild projetos_resumo.md and experiencias_resumo.md ──────────────────────

sync-context:
	@echo "🔄 Syncing all context files..."
	@claude "$$(cat prompts/sync_context.txt)"

# ── Generate adapted resume for a job posting ──────────────────────────────────

update-curriculo:
ifndef VAGA
	$(error VAGA is required. Usage: make update-curriculo VAGA="paste job description here")
endif
	@echo "📝 Generating tailored resume..."
	@claude "$$(sed 's|{{VAGA}}|$(VAGA)|g' prompts/update_curriculo.txt)"

# ── Export a resume .md to PDF ───────────────────────────────────────────────────

export-pdf:
ifndef MD
	$(error MD is required. Usage: make export-pdf MD=output/company_name/your-name-role-name.md)
endif
	@echo "📄 Exporting $(MD) to PDF..."
	@$(PYTHON) scripts/md_to_pdf.py "$(MD)"

# ── Set up Python virtual environment ─────────────────────────────────────────────

venv:
	@echo "🐍 Creating virtual environment and installing dependencies..."
	@python -m venv .venv
	@$(PYTHON) -m pip install --upgrade pip -q
	@$(PYTHON) -m pip install -r requirements.txt -q
	@echo "Done. Run 'make export-pdf MD=...' to convert a resume to PDF."