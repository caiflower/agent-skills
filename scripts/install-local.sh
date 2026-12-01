#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_SRC="${REPO_ROOT}/skills"
CANONICAL_DIR="${HOME}/.agents/skills"
AGENT_DIRS=(
  "${HOME}/.claude/skills"
  "${HOME}/.codex/skills"
)

mkdir -p "${CANONICAL_DIR}"

link_safe() {
  local target="$1"
  local link_path="$2"

  if [[ -L "${link_path}" ]]; then
    ln -sfn "${target}" "${link_path}"
    echo "updated: ${link_path} -> ${target}"
  elif [[ -e "${link_path}" ]]; then
    echo "skipped (exists and is not a symlink): ${link_path}" >&2
  else
    ln -s "${target}" "${link_path}"
    echo "linked:  ${link_path} -> ${target}"
  fi
}

for skill_dir in "${SKILLS_SRC}"/*/; do
  [[ -f "${skill_dir}/SKILL.md" ]] || continue
  skill_name="$(basename "${skill_dir}")"
  skill_abs="${skill_dir%/}"

  link_safe "${skill_abs}" "${CANONICAL_DIR}/${skill_name}"

  for agent_dir in "${AGENT_DIRS[@]}"; do
    mkdir -p "${agent_dir}"
    link_safe "../../.agents/skills/${skill_name}" "${agent_dir}/${skill_name}"
  done
done
