#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_SRC="${REPO_ROOT}/skills"
RULES_SRC="${REPO_ROOT}/rules/AGENTS.md"

CANONICAL_SKILLS_DIR="${HOME}/.agents/skills"
CANONICAL_RULES="${HOME}/.agents/AGENTS.md"
MEMORY_ROOT="${HOME}/.agents/memory"

SKILL_AGENT_DIRS=(
  "${HOME}/.claude/skills"
  "${HOME}/.codex/skills"
)

RULE_AGENT_TARGETS=(
  "${HOME}/.claude/CLAUDE.md"
  "${HOME}/.codex/AGENTS.md"
  "${HOME}/.gemini/config/GEMINI.md"
)

BACKUP_EXISTING=false
for arg in "$@"; do
  case "${arg}" in
    --backup) BACKUP_EXISTING=true ;;
    -h|--help)
      echo "Usage: $0 [--backup]"
      echo "  --backup  Back up existing non-symlink rule files before replacing with symlinks."
      exit 0
      ;;
    *)
      echo "Unknown option: ${arg}" >&2
      exit 1
      ;;
  esac
done

mkdir -p "${CANONICAL_SKILLS_DIR}" "${MEMORY_ROOT}/global" "${MEMORY_ROOT}/projects"

link_safe() {
  local target="$1"
  local link_path="$2"

  mkdir -p "$(dirname "${link_path}")"

  if [[ -L "${link_path}" ]]; then
    ln -sfn "${target}" "${link_path}"
    echo "updated: ${link_path} -> ${target}"
  elif [[ -e "${link_path}" ]]; then
    if [[ "${BACKUP_EXISTING}" == true ]]; then
      local backup_path="${link_path}.bak.$(date +%Y%m%d-%H%M%S)"
      mv "${link_path}" "${backup_path}"
      ln -s "${target}" "${link_path}"
      echo "backed up: ${backup_path}"
      echo "linked:    ${link_path} -> ${target}"
    else
      echo "skipped (exists and is not a symlink; re-run with --backup): ${link_path}" >&2
    fi
  else
    ln -s "${target}" "${link_path}"
    echo "linked:  ${link_path} -> ${target}"
  fi
}

for skill_dir in "${SKILLS_SRC}"/*/; do
  [[ -f "${skill_dir}/SKILL.md" ]] || continue
  skill_name="$(basename "${skill_dir}")"
  skill_abs="${skill_dir%/}"

  link_safe "${skill_abs}" "${CANONICAL_SKILLS_DIR}/${skill_name}"

  for agent_dir in "${SKILL_AGENT_DIRS[@]}"; do
    mkdir -p "${agent_dir}"
    link_safe "../../.agents/skills/${skill_name}" "${agent_dir}/${skill_name}"
  done
done

if [[ -f "${RULES_SRC}" ]]; then
  link_safe "${RULES_SRC}" "${CANONICAL_RULES}"
  for rule_target in "${RULE_AGENT_TARGETS[@]}"; do
    link_safe "${CANONICAL_RULES}" "${rule_target}"
  done
fi

if [[ ! -f "${MEMORY_ROOT}/global/MEMORY.md" ]]; then
  cat > "${MEMORY_ROOT}/global/MEMORY.md" <<'EOF'
# Global Local Memory

Machine-local notes shared across Antigravity, Claude Code, and Codex.
EOF
  echo "created: ${MEMORY_ROOT}/global/MEMORY.md"
fi
