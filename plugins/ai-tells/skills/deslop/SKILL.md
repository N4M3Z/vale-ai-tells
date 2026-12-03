---
name: deslop
description: "Remove machine-writing patterns from existing prose while preserving its facts. USE WHEN a guide needs a full review, a rewrite must preserve project terms, or published wording needs a source check. Use lint-only mode to repair Vale findings on settled text."
---

# deslop

## Prerequisites

Keep a copy of the original text. Locate the code or configuration that defines each behavior. Choose a second reader before the editor starts.

## Instructions

1. Ask the first reader for every finding across the full text. Let the number of findings determine the number of rows. A limit of 40 rows once left machine-writing patterns on a published page.
2. Before editing, give the editor the protected names. Include product names, defined terms, and names the project chose. In one cleanup, an editor replaced a chosen name with a generic noun in four places.
3. Change only the construction that the reader flagged. Leave each sentence without a finding intact. Keep one log row per edit with the file, place, old sentence, new sentence, kind, and reason.
4. Give the log and the surrounding text to the second reader. Use a person or another model. The editor cannot be the second reader. Compare every old sentence with the replacement. Check each fact, number, condition, scope qualifier, hedge, and name. For a cut, verify that each fact occurs elsewhere or that the removed text did not state a fact. Repair each loss and have the second reader check the repaired row.
5. Use the log again to check the revised claims against the source. Read the code or configuration for each claim, including exceptions to absolute statements. Record the source location. If the source contradicts the original, record the correction separately for the author. Resolve it before publication.

## Lint-only mode

If repotools is installed, use `fix-prose` for the workflow, `write-prose-fix` for wording edits, and `review-prose-fix` for independent review.

Otherwise, run the project's Vale check on the target file or use the supplied findings. Apply steps 2 to 4 to those findings. Run the same check again.

## Verification

Run the project's prose checks on the changed files, including any extracts. Check the links. Build the publication from the checked draft. Compare the published text with the checked draft. Include labels and numbers in the comparison. Record any difference and its location. If publication is pending, leave the comparison open.

## Troubleshooting

If a rule flags a true, literal sentence, preserve the wording. Verify the reading, record a narrow exception with its reason and report a shareable sentence to the pack.

## References

Use the [edit log example](references/edit-log.md) to prepare the changes for the second reader.
