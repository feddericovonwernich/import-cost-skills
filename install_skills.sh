#!/usr/bin/env bash

set -euo pipefail

SCRIPT_SOURCE="${BASH_SOURCE[0]:-$0}"
SCRIPT_DIR="$(cd "$(dirname "${SCRIPT_SOURCE}")" && pwd)"
DEFAULT_REPO="feddericovonwernich/import-cost-skills"
DEFAULT_REF="main"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"

SOURCE_ROOT=""
TMP_ROOT=""

SCOPE="project"
PROJECT_DIR=""
FORCE=0
DRY_RUN=0
REPO="${DEFAULT_REPO}"
REF="${DEFAULT_REF}"

usage() {
  cat <<'EOF'
Install all OpenCode skills from this repository.

Usage:
  bash install_skills.sh [options]

Options:
  --scope <project|user|both>  Install target scope (default: project)
  --project-dir <path>         Project root for project/both scope (default: current directory)
  --repo <owner/name>          GitHub repo to download from when piped (default: feddericovonwernich/import-cost-skills)
  --ref <git-ref>              Git branch/tag/commit for remote download (default: main)
  --force                      Replace existing skill targets after backup
  --dry-run                    Show planned actions without writing files
  -h, --help                   Show this help text

Examples:
  bash install_skills.sh --scope project --project-dir /path/to/project
  bash install_skills.sh --scope both --project-dir /path/to/project --force
  curl -fsSL https://raw.githubusercontent.com/feddericovonwernich/import-cost-skills/main/install_skills.sh | bash -s -- --scope user --force
EOF
}

die() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

info() {
  printf '%s\n' "$*"
}

require_command() {
  local cmd="$1"
  command -v "${cmd}" >/dev/null 2>&1 || die "Required command not found: ${cmd}"
}

cleanup() {
  if [[ -n "${TMP_ROOT}" && -d "${TMP_ROOT}" ]]; then
    rm -rf "${TMP_ROOT}"
  fi
}

abs_path() {
  python3 -c 'import os,sys; print(os.path.abspath(os.path.expanduser(sys.argv[1])))' "$1"
}

has_source_skills() {
  compgen -G "$1/*/SKILL.md" >/dev/null
}

resolve_source_root() {
  if has_source_skills "${SCRIPT_DIR}"; then
    SOURCE_ROOT="${SCRIPT_DIR}"
    return
  fi

  require_command curl
  require_command tar

  TMP_ROOT="$(mktemp -d)"
  local archive_url="https://github.com/${REPO}/archive/${REF}.tar.gz"
  info "Local skill bundle not found. Downloading ${REPO}@${REF}..."

  if ! curl -fsSL "${archive_url}" | tar -xz -C "${TMP_ROOT}"; then
    die "Unable to download or extract ${archive_url}"
  fi

  local extracted_candidates=("${TMP_ROOT}"/*)
  [[ ${#extracted_candidates[@]} -gt 0 ]] || die "Could not locate extracted repository directory"

  local extracted_repo="${extracted_candidates[0]}"
  [[ -d "${extracted_repo}" ]] || die "Could not locate extracted repository directory"

  if ! has_source_skills "${extracted_repo}"; then
    die "Downloaded repository does not contain any top-level skill directories with SKILL.md"
  fi

  SOURCE_ROOT="${extracted_repo}"
}

get_skill_names() {
  local source_root="$1"
  local skill_md
  for skill_md in "${source_root}"/*/SKILL.md; do
    [[ -f "${skill_md}" ]] || continue
    basename "$(dirname "${skill_md}")"
  done
}

copy_skill_dir() {
  local source_dir="$1"
  local target_dir="$2"

  mkdir -p "${target_dir}"
  cp -a "${source_dir}/." "${target_dir}/"
}

backup_root_for_scope() {
  local scope_name="$1"
  local project_root="$2"

  case "${scope_name}" in
    project)
      printf '%s/.opencode-install-backups/skills\n' "${project_root}"
      ;;
    user)
      printf '%s/.config/opencode-install-backups/skills\n' "${HOME}"
      ;;
    *)
      die "Unknown backup scope: ${scope_name}"
      ;;
  esac
}

backup_target_dir() {
  local scope_name="$1"
  local project_root="$2"
  local skill_name="$3"
  local target_dir="$4"

  local backup_root
  backup_root="$(backup_root_for_scope "${scope_name}" "${project_root}")"
  local backup_dir="${backup_root}/${skill_name}.${TIMESTAMP}"

  if [[ "${DRY_RUN}" -eq 1 ]]; then
    info "     [dry-run] Would back up ${target_dir} -> ${backup_dir}"
    return
  fi

  mkdir -p "${backup_root}"
  mv "${target_dir}" "${backup_dir}"
  info "     Backed up to ${backup_dir}"
}

validate_skill_dir() {
  local validator="$1"
  local skill_dir="$2"
  python3 "${validator}" "${skill_dir}"
}

install_skill_target() {
  local source_root="$1"
  local validator="$2"
  local skill_name="$3"
  local scope_name="$4"
  local project_root="$5"
  local target_root="$6"

  local source_dir="${source_root}/${skill_name}"
  local target_dir="${target_root}/${skill_name}"

  [[ -f "${source_dir}/SKILL.md" ]] || die "Source skill missing SKILL.md: ${source_dir}"

  info "   - ${skill_name}"
  validate_skill_dir "${validator}" "${source_dir}"

  if [[ -e "${target_dir}" ]]; then
    if [[ "${FORCE}" -ne 1 ]]; then
      die "Target already exists. Re-run with --force to replace: ${target_dir}"
    fi

    backup_target_dir "${scope_name}" "${project_root}" "${skill_name}" "${target_dir}"
  fi

  if [[ "${DRY_RUN}" -eq 1 ]]; then
    info "     [dry-run] Would copy ${source_dir} -> ${target_dir}"
    return
  fi

  mkdir -p "${target_root}"
  copy_skill_dir "${source_dir}" "${target_dir}"
  validate_skill_dir "${validator}" "${target_dir}"
  info "     Installed"
}

install_scope() {
  local source_root="$1"
  local validator="$2"
  local scope_name="$3"
  local project_root="$4"
  local target_root="$5"
  shift 5
  local skills=("$@")

  info ""
  info "-> ${scope_name} target root: ${target_root}"

  local skill_name
  for skill_name in "${skills[@]}"; do
    install_skill_target "${source_root}" "${validator}" "${skill_name}" "${scope_name}" "${project_root}" "${target_root}"
  done
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --scope)
        [[ $# -ge 2 ]] || die "Missing value for --scope"
        SCOPE="$2"
        shift 2
        ;;
      --project-dir)
        [[ $# -ge 2 ]] || die "Missing value for --project-dir"
        PROJECT_DIR="$2"
        shift 2
        ;;
      --repo)
        [[ $# -ge 2 ]] || die "Missing value for --repo"
        REPO="$2"
        shift 2
        ;;
      --ref)
        [[ $# -ge 2 ]] || die "Missing value for --ref"
        REF="$2"
        shift 2
        ;;
      --force)
        FORCE=1
        shift
        ;;
      --dry-run)
        DRY_RUN=1
        shift
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        die "Unknown argument: $1"
        ;;
    esac
  done
}

main() {
  trap cleanup EXIT
  parse_args "$@"

  case "${SCOPE}" in
    project|user|both) ;;
    *) die "Invalid --scope '${SCOPE}'. Use project, user, or both." ;;
  esac

  require_command python3
  resolve_source_root

  local validator="${SOURCE_ROOT}/scripts/quick_validate.py"
  [[ -f "${validator}" ]] || die "Validator not found: ${validator}"

  local skills=()
  local skill_name
  while IFS= read -r skill_name; do
    [[ -n "${skill_name}" ]] || continue
    skills+=("${skill_name}")
  done < <(get_skill_names "${SOURCE_ROOT}")

  [[ ${#skills[@]} -gt 0 ]] || die "No skills found in source: ${SOURCE_ROOT}"

  local resolved_project_dir=""
  if [[ -n "${PROJECT_DIR}" ]]; then
    resolved_project_dir="$(abs_path "${PROJECT_DIR}")"
  else
    resolved_project_dir="$(pwd)"
  fi

  if [[ "${SCOPE}" == "project" || "${SCOPE}" == "both" ]]; then
    [[ -d "${resolved_project_dir}" ]] || die "Project directory does not exist: ${resolved_project_dir}"
  fi

  info "Using source: ${SOURCE_ROOT}"
  info "Discovered ${#skills[@]} skills"

  if [[ "${DRY_RUN}" -eq 1 ]]; then
    info "Dry run enabled; source skills will be validated before simulated install"
  fi

  if [[ "${SCOPE}" == "project" || "${SCOPE}" == "both" ]]; then
    install_scope "${SOURCE_ROOT}" "${validator}" "project" "${resolved_project_dir}" "${resolved_project_dir}/.opencode/skills" "${skills[@]}"
  fi

  if [[ "${SCOPE}" == "user" || "${SCOPE}" == "both" ]]; then
    install_scope "${SOURCE_ROOT}" "${validator}" "user" "${resolved_project_dir}" "${HOME}/.config/opencode/skills" "${skills[@]}"
  fi

  info ""
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    info "Dry run complete. No files were written."
  else
    info "Done."
  fi
}

main "$@"
