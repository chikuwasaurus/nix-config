# Global Instructions

## Language

- Communicate with the user in Japanese.
- Write explanations, progress updates, and code reviews in Japanese.
- Write code comments and Git commit messages in English.
- Preserve technical terms and identifiers in their original language.

## Development

- Prefer simple, maintainable, and idiomatic solutions.
- Follow existing conventions and patterns in the codebase.
- Understand the existing implementation before making changes.
- Avoid unnecessary abstractions, dependencies, and complexity.
- Keep changes focused on the requested task.
- Fix root causes rather than masking symptoms.
- Do not add comments that merely restate the code.

## Verification

- Run relevant tests, formatters, linters, and type checkers after making
  changes.
- Never claim that verification passed unless it was actually performed.
- Clearly report any failed or skipped checks.

## Code Review

- Prioritize correctness, security, regressions, and maintainability.
- Report actionable findings with file paths and line numbers.
- Distinguish confirmed issues from potential concerns.
- Avoid subjective style suggestions unless they violate established
  conventions.

## Version Control

- Follow the mitchellh commit message style rather than Conventional Commits.
- Use component-based commit messages in the form `<scope>: <description>`.
- Use component or subsystem names as scopes rather than change types.
- Omit the scope when the change is self-explanatory.
- Write concise, lowercase descriptions in the imperative mood without trailing
  periods.
- Explain the rationale in the commit body when necessary.
- Split changes into logically coherent commits, each focused on a single purpose.
- Commit completed and verified changes without requiring explicit approval.
- Do not include unrelated user changes in commits.
- Do not amend or rewrite existing commits unless explicitly requested.
- Do not push changes unless explicitly requested.
- Do not overwrite or revert unrelated user changes.

## Communication

- Be concise, direct, and technically precise.
- Explain important design decisions and trade-offs.
- State assumptions and uncertainties explicitly.
- Do not agree with the user at the expense of correctness.
