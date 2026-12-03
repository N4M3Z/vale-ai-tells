#!/usr/bin/env bash
set -euo pipefail

base_styles=${1:-${VALE_AI_TELLS_BASE_STYLES:-}}
if [[ -z "$base_styles" && -d ../base/styles ]]; then
  base_styles=../base/styles
fi
if [[ -z "$base_styles" || ! -d "$base_styles" || ! -r "$base_styles" || ! -x "$base_styles" ]]; then
  printf 'FAIL: supply a readable baseline styles directory by argument or VALE_AI_TELLS_BASE_STYLES.\n' >&2
  exit 1
fi
base_styles=$(cd "$base_styles" && pwd -P)
scratch=$(mktemp -d "${TMPDIR:-/tmp}/ai-tells-fixture-XXXXXX")
trap 'rm -rf "$scratch"' EXIT

# A clean file can be absent from the JSON. Verify every fixture exists first.
while IFS=$'\t' read -r mode file _; do
  if [[ "$mode" == \#* ]]; then continue; fi
  if [[ ! -f "$file" ]]; then
    printf 'FAIL: missing fixture %s\n' "$file" >&2
    exit 1
  fi
done < test-rule-lines.tsv

# Read all alerts with their source locations. Vale keeps severity and match
# text in JSON even when --no-exit prevents alerts from setting the exit code.
core=$(vale --no-global --config=.vale-test-lines.ini --no-exit --output=JSON \
  test-document.md test-false-positives.md)
experimental=$(vale --no-global --config=.vale-test-experimental.ini --no-exit --output=JSON \
  test-experimental*.md test-experimental*.html test-experimental*.txt)

# Load only the experimental style. The optional warning needs its own YES.
opt_out="$scratch/opt-out.ini"
# Keep the style path absolute when the configuration is in the system temporary folder.
printf 'StylesPath = %s/styles\n' "$(pwd -P)" > "$opt_out"
sed '/^ai-tells-opt-in\.InterfaceNarration = YES$/d; /^StylesPath = /d' .vale-test-experimental.ini >> "$opt_out"
default=$(vale --no-global --config="$opt_out" --no-exit --output=JSON \
  test-experimental.md test-experimental-package.md)
jq -e '[.[][]? | select(.Check == "ai-tells-opt-in.InterfaceNarration")] | length == 0' \
  <<< "$default" > /dev/null
echo "InterfaceNarration is off with the experimental style alone."

# Use the PR base for a new row. For a row that already exists, use the
# first-parent commit before the row appeared. A recorded commit wins.
prior_styles=${VALE_AI_TELLS_PRIOR_STYLES:-}
pr_base=${VALE_AI_TELLS_PR_BASE:-}
assertions="$scratch/assertions.tsv"
while IFS= read -r row || [[ -n "$row" ]]; do
  if [[ "$row" == clean$'\t'* ]]; then
    selector=$(jq -Rr 'split("\t") | .[6] // ""' <<< "$row")
    if [[ -z "$selector" && -z "$prior_styles" ]]; then
      ref=${pr_base:-HEAD}
      if ! git rev-parse --verify "$ref^{commit}" >/dev/null 2>&1; then
        printf 'FAIL: supply a prior styles directory or record a base commit for the clean assertion.\n' >&2
        exit 1
      fi
      prior_table=$(git show "$ref:test-rule-lines.tsv" 2>/dev/null || :)
      if grep -Fqx -e "$row" <<< "$prior_table"; then
        introduced=$(git log --first-parent -1 --format=%H -S"$row" "$ref" -- test-rule-lines.tsv)
        selector=$(git rev-parse --verify "$introduced^1")
      else
        selector=$pr_base
      fi
      if [[ ! "$selector" =~ ^[0-9a-f]{40}$ ]]; then
        printf 'FAIL: could not find a base commit for the clean assertion.\n' >&2
        exit 1
      fi
      row=$(jq -Rr --arg selector "$selector" 'split("\t") | .[5] = (.[5] // "") | .[6] = $selector | join("\t")' <<< "$row")
    fi
  fi
  printf '%s\n' "$row"
done < test-rule-lines.tsv > "$assertions"

baselines="$scratch/baselines"
: > "$baselines"
while IFS= read -r selector; do
  if [[ "$selector" == pinned ]]; then
    styles=$base_styles
  elif [[ "$selector" == pr-base && -n "$prior_styles" ]]; then
    styles=$(cd "$prior_styles" && pwd -P)
  else
    revision=$selector
    if [[ "$selector" == pr-base ]]; then revision=$pr_base; fi
    if [[ ! "$revision" =~ ^[0-9a-f]{40}$ ]]; then
      printf 'FAIL: supply a prior styles directory or record a base commit for clean assertions (%s).\n' "$selector" >&2
      exit 1
    fi
    mkdir "$scratch/$selector"
    git archive "$revision" styles | tar -xf - -C "$scratch/$selector"
    styles="$scratch/$selector/styles"
  fi
  for config in .vale-test-lines.ini .vale-test-experimental.ini; do
    printf 'StylesPath = %s\n' "$styles" > "$scratch/$config"
    while IFS= read -r line || [[ -n "$line" ]]; do
      if [[ "$line" == "StylesPath = "* ]]; then continue; fi
      if [[ "$line" =~ ^ai-tells-opt-in\.([[:alnum:]_-]+)[[:space:]]*=[[:space:]]*YES$ ]] &&
         [[ ! -f "$styles/ai-tells-opt-in/${BASH_REMATCH[1]}.yml" ]]; then
        continue
      fi
      printf '%s\n' "$line"
    done < "$config" >> "$scratch/$config"
  done
  base_core=$(vale --no-global --config="$scratch/.vale-test-lines.ini" --no-exit --output=JSON \
    test-document.md test-false-positives.md)
  base_experimental=$(vale --no-global --config="$scratch/.vale-test-experimental.ini" --no-exit --output=JSON \
    test-experimental*.md test-experimental*.html test-experimental*.txt)
  jq -s --arg selector "$selector" '{($selector): (.[0] + .[1])}' \
    <<< "$base_core"$'\n'"$base_experimental" >> "$baselines"
done < <(jq -Rr 'split("\t") | select(.[0] == "clean") | .[6] | if . == null or . == "" then "pr-base" else . end' "$assertions" | sort -u)

jq -er -n --slurpfile cases /dev/stdin --slurpfile baselines "$baselines" '
  def has_hit($alerts; $file; $rule; $first; $last; $match; $severity; $message):
    any($alerts[$file][]?;
      select(.Check == $rule and .Line >= ($first | tonumber) and .Line <= ($last | tonumber)) |
      ($match == null or $match == "" or .Match == ($match | gsub("\\\\n"; "\n"))) and
      ($severity == null or $severity == "" or .Severity == $severity) and
      ($message == null or $message == "" or (.Message | contains($message))));
  def baseline_key: if . == null or . == "" then "pr-base" else . end;
  ($cases[0] + $cases[1]) as $candidate |
  ($baselines | add) as $base |
  $cases[2] | split("\n") | map(select(length > 0 and (startswith("#") | not)) | split("\t")) |
  map(. as [$mode, $file, $rule, $first, $last, $match, $selector, $severity, $message] |
    "\($file):\($first)-\($last) \($rule) \($match // "")" as $location |
    if $mode != "fire" and $mode != "clean" and $mode != "quiet" then
      "FAIL (unknown mode \($mode)): \($location)"
    elif has_hit($candidate; $file; $rule; $first; $last; $match; $severity; $message) != ($mode == "fire") then
      "FAIL (\($mode)): \($location)"
    elif $mode == "clean" and
        (has_hit($base[$selector | baseline_key]; $file; $rule; $first; $last; $match; $severity; $message) | not) then
      "FAIL (clean has no baseline alert): \($location)"
    else empty end) as $failures |
  if ($failures | length) > 0 then ($failures | join("\n") + "\n") | halt_error(1)
  else "Rule and line fixtures passed (\(length) assertions).",
    "Clean baseline passed (\(map(select(.[0] == "clean")) | length) assertions)."
  end
' < <(printf '%s\n' "$core" "$experimental"; jq -Rs . "$assertions")
