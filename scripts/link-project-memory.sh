#!/usr/bin/env bash
set -euo pipefail

MEMORY_PROJECTS_DIR="${HOME}/.agents/memory/projects"
CLAUDE_PROJECTS_DIR="${HOME}/.claude/projects"
DEFAULT_SCAN_ROOT="${HOME}/code"

mkdir -p "${MEMORY_PROJECTS_DIR}"

encode_claude_path() {
  local abs_path="$1"
  printf '%s' "${abs_path}" | sed 's|[/.]|-|g'
}

link_one_repo() {
  local repo_path="$1"
  local project_key="${2:-$(basename "${repo_path}")}"

  if [[ ! -d "${repo_path}" ]]; then
    echo "skipped (not a directory): ${repo_path}" >&2
    return 1
  fi

  local abs_path
  abs_path="$(cd "${repo_path}" && pwd)"
  local encoded
  encoded="$(encode_claude_path "${abs_path}")"
  local claude_proj_dir="${CLAUDE_PROJECTS_DIR}/${encoded}"
  local claude_mem_dir="${claude_proj_dir}/memory"
  local shared_mem_dir="${MEMORY_PROJECTS_DIR}/${project_key}"

  mkdir -p "${shared_mem_dir}" "${claude_proj_dir}"

  if [[ -L "${claude_mem_dir}" ]]; then
    ln -sfn "${shared_mem_dir}" "${claude_mem_dir}"
    echo "updated: ${claude_mem_dir} -> ${shared_mem_dir}"
  elif [[ -d "${claude_mem_dir}" ]]; then
    # Move existing files into shared store without clobbering newer shared files.
    shopt -s nullglob dotglob
    for item in "${claude_mem_dir}"/*; do
      local base
      base="$(basename "${item}")"
      if [[ ! -e "${shared_mem_dir}/${base}" ]]; then
        mv "${item}" "${shared_mem_dir}/${base}"
        echo "migrated: ${base} -> ${shared_mem_dir}/"
      else
        echo "kept existing shared file: ${shared_mem_dir}/${base}" >&2
      fi
    done
    shopt -u nullglob dotglob

    if [[ -z "$(ls -A "${claude_mem_dir}")" ]]; then
      rmdir "${claude_mem_dir}"
      ln -s "${shared_mem_dir}" "${claude_mem_dir}"
      echo "linked:  ${claude_mem_dir} -> ${shared_mem_dir}"
    else
      echo "skipped symlink (unmigrated files remain): ${claude_mem_dir}" >&2
      return 1
    fi
  else
    ln -s "${shared_mem_dir}" "${claude_mem_dir}"
    echo "linked:  ${claude_mem_dir} -> ${shared_mem_dir}"
  fi

  if [[ ! -f "${shared_mem_dir}/MEMORY.md" ]]; then
    cat > "${shared_mem_dir}/MEMORY.md" <<EOF
# ${project_key} Memory
EOF
    echo "created: ${shared_mem_dir}/MEMORY.md"
  fi
}

scan_and_link() {
  local scan_root="$1"
  [[ -d "${scan_root}" ]] || return 0

  while IFS= read -r git_dir; do
    local repo_path="${git_dir%/.git}"
    local encoded
    encoded="$(encode_claude_path "${repo_path}")"
    if [[ -d "${CLAUDE_PROJECTS_DIR}/${encoded}" ]]; then
      link_one_repo "${repo_path}"
    fi
  done < <(find "${scan_root}" -maxdepth 3 -name ".git" 2>/dev/null)
}

case "${1:-}" in
  ""|--scan)
    scan_and_link "${2:-${DEFAULT_SCAN_ROOT}}"
    ;;
  -h|--help)
    echo "Usage:"
    echo "  $0 [--scan [scan_root]]        Link all git repos under scan_root (default: ~/code) that exist in ~/.claude/projects/"
    echo "  $0 <repo_path> [project_key]   Link a specific repository's Claude memory to ~/.agents/memory/projects/<project_key>"
    ;;
  *)
    link_one_repo "$1" "${2:-}"
    ;;
esac
