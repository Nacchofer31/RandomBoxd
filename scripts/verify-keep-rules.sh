#!/usr/bin/env bash
#
# Proguard keep-rules guard for RandomBoxd.
#
# Why this exists
# ---------------
# androidx.navigation turns a route argument's kotlinx-serialization descriptor into a
# NavType by reflectively resolving the descriptor `serialName` with `Class.forName(...)`.
# kotlinx-serialization's bundled R8 rules explicitly ALLOW obfuscation of @Serializable
# classes, so R8 is free to rename an enum that is baked into a serialName string. The
# runtime then looks for the original FQCN, finds nothing, and every launch / back-stack
# restore of that route dies with:
#   IllegalArgumentException: Cannot find class with name "<FQCN>"
#
# v1.7.0 shipped this bug: `TournamentSize` became `pb4` in mapping.txt and the tournament
# route crashed on open. The fix was a `-keep class <FQCN> { *; }` rule per enum.
#
# This guard makes the invariant explicit and machine-checked, at two levels:
#
#   Level 1 (source, no Gradle build needed)
#     Every `@Serializable enum class` under composeApp/src/commonMain must be covered by a
#     `-keep class` rule in androidApp/proguard-rules.pro. This is what would have caught the
#     bug the moment TournamentSize was added as a route argument.
#
#   Level 2 (mapping, only when a release build left build/outputs/mapping/release/mapping.txt)
#     Every `-keep class <FQCN>` rule must appear in mapping.txt as an identity line
#     `<FQCN> -> <FQCN>:`. A renamed class means R8 defeated the rule (bad rule syntax, an
#     allowobfuscation consumer rule, a changed rule file, ...). This validates the mapping of
#     the artifact actually being built/shipped.
#
# Usage
#   scripts/verify-keep-rules.sh            # works from the repo root or from anywhere
#
# Exit codes
#   0  all checks passed (Level 2 may be skipped with a notice)
#   1  a keep rule is missing and/or a class was obfuscated
#   2  a required input file is missing (proguard-rules.pro)
#
# Optional env overrides (used by the negative tests documented in the PR, and handy locally):
#   SOURCE_ROOT    root of the Kotlin sources to scan (default: composeApp/src/commonMain)
#   PROGUARD_FILE  proguard config to read         (default: androidApp/proguard-rules.pro)
#   MAPPING_FILE   R8 mapping to validate          (default: androidApp/build/outputs/mapping/release/mapping.txt)
#
# Dependencies: bash (4.4+), find/findutils (xargs), awk, grep. Nothing else.

set -euo pipefail

# ---------------------------------------------------------------------------
# Resolve the repo root from this script's location so the guard works no
# matter which directory it is invoked from (CI runs it from the repo root,
# a developer might run it from androidApp/).
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"

SOURCE_ROOT="${SOURCE_ROOT:-${REPO_ROOT}/composeApp/src/commonMain}"
PROGUARD_FILE="${PROGUARD_FILE:-${REPO_ROOT}/androidApp/proguard-rules.pro}"
MAPPING_FILE="${MAPPING_FILE:-${REPO_ROOT}/androidApp/build/outputs/mapping/release/mapping.txt}"

# Colour only when attached to a terminal, so CI logs stay plain.
if [ -t 1 ]; then
    RED=$'\033[31m'
    GREEN=$'\033[32m'
    YELLOW=$'\033[33m'
    BOLD=$'\033[1m'
    RESET=$'\033[0m'
else
    RED=''
    GREEN=''
    YELLOW=''
    BOLD=''
    RESET=''
fi

FAILED=0

fail() { printf '%s✗ %s%s\n' "${RED}" "$*" "${RESET}" >&2; }
warn() { printf '%s! %s%s\n' "${YELLOW}" "$*" "${RESET}"; }
ok() { printf '%s✓ %s%s\n' "${GREEN}" "$*" "${RESET}"; }
info() { printf '%s\n' "$*"; }

# ---------------------------------------------------------------------------
# Level 1a: collect the FQCN of every `@Serializable enum class` in commonMain.
#
# A file-scoped awk pass keeps the `package` declaration around so nested
# directories do not have to mirror the Kotlin package. It tracks whether an
# `@Serializable` annotation is "pending" (the annotation may be followed by
# other annotations, blank lines or KDoc before the declaration) and clears that
# state as soon as a non-enum declaration shows up, so a `@Serializable` class
# never leaks its annotation onto a later enum in the same file.
# ---------------------------------------------------------------------------
collect_serializable_enums() {
    local source_root="$1"
    # `awk '!seen[$0]++'` de-duplicates without relying on sort(1).
    find "${source_root}" -type f -name '*.kt' -print0 2>/dev/null |
        xargs -0 awk '
            FNR == 1 { pkg = ""; pending = 0; in_block = 0 }

            # --- comment tracking (skip commented-out code) ------------------
            in_block {
                if ($0 ~ /\*\//) { in_block = 0 }
                next
            }
            /^[[:space:]]*\/\*/ && $0 !~ /\*\// { in_block = 1; next }
            /^[[:space:]]*(\/\/|\*)/        { next }

            # --- package declaration ----------------------------------------
            /^[[:space:]]*package[[:space:]]+/ {
                pkg = $0
                sub(/^[[:space:]]*package[[:space:]]+/, "", pkg)
                sub(/[;[:space:]].*$/, "", pkg)
                next
            }

            # --- @Serializable (optionally qualified / with arguments) ------
            /^[[:space:]]*@([A-Za-z0-9_.]+\.)?[Ss]erializable([[:space:](]|$)/ {
                pending = 1
                next
            }

            # --- any other declaration resets the pending annotation --------
            /^[[:space:]]*(public |internal |private |protected |data |sealed |abstract |open |value |inline |expect |actual |annotation |fun |object |interface |class |type[Aa]lias )/ {
                pending = 0
                next
            }

            # --- enum class: emit when annotated ----------------------------
            /^[[:space:]]*([A-Za-z]+[[:space:]]+)*enum[[:space:]]+class[[:space:]]+/ {
                if (pending) {
                    name = $0
                    sub(/^[[:space:]]*([A-Za-z]+[[:space:]]+)*enum[[:space:]]+class[[:space:]]+/, "", name)
                    sub(/[^A-Za-z0-9_].*$/, "", name)
                    if (name != "") { print (pkg == "" ? name : pkg "." name) }
                }
                pending = 0
                next
            }
        ' |
        awk '!seen[$0]++'
}

# ---------------------------------------------------------------------------
# Level 1b: collect every `-keep class <FQCN>` entry from the proguard config.
# Comments are stripped first so a commented-out rule does not count as cover.
# ---------------------------------------------------------------------------
collect_keep_rules() {
    local proguard_file="$1"
    awk '
        {
            line = $0
            sub(/#.*/, "", line)
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", line)
            if (line == "") next
            if (line !~ /^-keep[[:space:]]+class[[:space:]]+/) next
            sub(/^-keep[[:space:]]+class[[:space:]]+/, "", line)
            sub(/[[:space:]{;].*$/, "", line)
            if (line != "") print line
        }
    ' "${proguard_file}" | awk '!seen[$0]++'
}

# ---------------------------------------------------------------------------
# Level 1 main
# ---------------------------------------------------------------------------
if [ ! -f "${PROGUARD_FILE}" ]; then
    fail "proguard config not found: ${PROGUARD_FILE}"
    exit 2
fi
if [ ! -d "${SOURCE_ROOT}" ]; then
    fail "source root not found: ${SOURCE_ROOT}"
    exit 2
fi

mapfile -t ENUMS < <(collect_serializable_enums "${SOURCE_ROOT}")
mapfile -t KEEP_RULES < <(collect_keep_rules "${PROGUARD_FILE}")

info "${BOLD}Level 1 — source check${RESET}"
info "  sources : ${SOURCE_ROOT#"${REPO_ROOT}/"}"
info "  rules   : ${PROGUARD_FILE#"${REPO_ROOT}/"}"
info "  @Serializable enums found : ${#ENUMS[@]}"
info "  '-keep class' rules found : ${#KEEP_RULES[@]}"

if [ "${#ENUMS[@]}" -eq 0 ]; then
    warn "no @Serializable enums found — the source parse may be stale, check ${SOURCE_ROOT#"${REPO_ROOT}/"}"
fi

MISSING_RULES=()
if [ "${#ENUMS[@]}" -gt 0 ]; then
    for fqcn in "${ENUMS[@]}"; do
        covered=0
        for rule in "${KEEP_RULES[@]}"; do
            if [ "${fqcn}" = "${rule}" ]; then
                covered=1
                break
            fi
            # Unquoted RHS on purpose: a rule may be a wildcard such as
            # com.example.** that still preserves the class name.
            # shellcheck disable=SC2053
            if [[ "${fqcn}" == ${rule} ]]; then
                covered=1
                break
            fi
        done
        if [ "${covered}" -eq 0 ]; then
            MISSING_RULES+=("${fqcn}")
        fi
    done
fi

if [ "${#MISSING_RULES[@]}" -gt 0 ]; then
    FAILED=1
    fail "${#MISSING_RULES[@]} @Serializable enum class(es) have no '-keep class' rule:"
    for fqcn in "${MISSING_RULES[@]}"; do
        printf '    - %s\n' "${fqcn}" >&2
        printf '      add to %s:\n' "${PROGUARD_FILE#"${REPO_ROOT}/"}" >&2
        printf '        -keep class %s { *; }\n' "${fqcn}" >&2
    done
    printf '\n' >&2
    printf '  R8 is allowed to obfuscate @Serializable classes, but androidx.navigation\n' >&2
    printf '  resolves route-argument enums with Class.forName(<serialName>). Without the\n' >&2
    printf '  rule the class is renamed and the route crashes at runtime on a minified build.\n' >&2
else
    ok "every @Serializable enum is covered by a '-keep class' rule"
fi

# ---------------------------------------------------------------------------
# Level 2: validate the rules against the real R8 mapping (release build only).
# ---------------------------------------------------------------------------
info ""
info "${BOLD}Level 2 — R8 mapping check${RESET}"

if [ ! -f "${MAPPING_FILE}" ]; then
    info "  ${YELLOW}skipped${RESET}: no mapping file at ${MAPPING_FILE#"${REPO_ROOT}/"}"
    info "  generate one with: ./gradlew androidApp:assembleRelease"
else
    info "  mapping : ${MAPPING_FILE#"${REPO_ROOT}/"}"
    OBFUSCATED=()
    CHECKED=0
    for rule in "${KEEP_RULES[@]}"; do
        # Wildcard rules cannot be asserted one-by-one against the mapping.
        case "${rule}" in
        *'*'* | *'?'*)
            warn "skipping wildcard rule '${rule}' (cannot assert identity in mapping.txt)"
            continue
            ;;
        esac
        CHECKED=$((CHECKED + 1))
        identity="${rule} -> ${rule}:"
        if grep -Fqx -- "${identity}" "${MAPPING_FILE}"; then
            continue
        fi
        OBFUSCATED+=("${rule}")
    done

    if [ "${#OBFUSCATED[@]}" -gt 0 ]; then
        FAILED=1
        fail "${#OBFUSCATED[@]} kept class(es) are missing or renamed in mapping.txt:"
        for rule in "${OBFUSCATED[@]}"; do
            printf '    - %s\n' "${rule}" >&2
            printf '      expected: %s -> %s:\n' "${rule}" "${rule}" >&2
            actual="$(grep -F -m 1 -- "${rule} -> " "${MAPPING_FILE}" || true)"
            if [ -n "${actual}" ]; then
                printf '      actual  : %s\n' "${actual}" >&2
            else
                printf '      actual  : <not present in mapping.txt>\n' >&2
            fi
        done
        printf '\n  The keep rule did not survive R8. Check for an allowobfuscation\n' >&2
        printf '  consumer rule (kotlinx-serialization ships one) or a typo in the FQCN.\n' >&2
    else
        if [ "${CHECKED}" -eq 0 ]; then
            warn "no exact '-keep class' rules to validate against the mapping"
        else
            ok "${CHECKED} kept class(es) are un-obfuscated in the release mapping"
        fi
    fi
fi

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
info ""
if [ "${FAILED}" -ne 0 ]; then
    printf '%s✗ proguard keep-rules guard FAILED%s\n' "${RED}${BOLD}" "${RESET}" >&2
    exit 1
fi
printf '%s✓ proguard keep-rules guard PASSED%s\n' "${GREEN}${BOLD}" "${RESET}"
exit 0
