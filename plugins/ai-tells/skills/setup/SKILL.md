---
name: setup
description: "Configure Vale for project prose. USE WHEN a draft passes without an expected alert, a generator writes text, or readers see prose in HTML or data files. NOT FOR lint repair on settled text (fix-prose). Use write-prose-fix for its wording edits and review-prose-fix for independent review."
---

# setup

## Prerequisites

Identify where writers save drafts and where the build gets the text that readers see. Find the Vale configuration for each path.

## Instructions

1. Add the pack to the configuration that covers the drafts. Keep the existing styles. Other styles can report a clean draft even when the pack never read it.
2. Prove coverage with a sentence that triggers a named pack rule. Send the sentence through Vale under the draft's exact path. Check for that rule in the output.
3. Set the warning policy. Use `error` for a construction that is a tell in each reading. A `warning` marks a form with a possible literal reading. The writer decides whether to keep it. Vale exits zero when a run reports only warnings. Record whether the wrapper fails on warnings or lists each warning for a decision before publication.
4. For text outside Markdown, extract the reader's words from each HTML block, script string, or JSON value. Give each source block its own Markdown section. Put the source path and location in the heading. Skip code. Omit recorded input and output such as prompts and terminal transcripts. Lint the extract. A document measure can combine unrelated blocks if they share a section.
5. For HTML that Vale reads directly, configure the classes it must ignore. Probe the visible prose and check that Vale skips the terminal and code samples.
6. Run the lint on changed files after a script, generator, or formatter writes them. An editor hook runs only on writes through its tool. Regenerate and lint any affected extracts.

## Verification

Record the draft path and the rule that matched the probe. Run Vale on the actual draft. Read each warning under the project's policy.

## Troubleshooting

If the probe is silent, check the selected configuration and its path sections. The repository's draft check reports `unscoped-path` for a silent probe. An alert from another style still leaves pack coverage unproved.

`MinAlertLevel = error` hides warnings. An opt-in rule needs its own setting. If a controlled-language style requires full forms, resolve the conflict with `ai-tells-experimental.ContractionAvoidance`. Choose which rule applies and document the choice.

For a false alert, verify the literal reading against the source. Keep the literal sentence and turn off only that rule for the block or file and record the reason. Report a shareable example to the pack. In one cleanup, sixteen literal sentences led to fixes in five rules.

## References

Use the [coverage probe and configuration examples](references/coverage.md) to test a path or record a literal exception.
