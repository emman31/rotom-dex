# Project instructions

- Use LF (`\n`) line endings for every text file in this repository. Do not introduce CRLF line endings.
- Before finishing a change that creates or edits text files, run `bin/normalize-line-endings --check`. If it reports files, normalize them with `bin/normalize-line-endings` and inspect the resulting diff.
- Do not normalize generated or binary data under excluded build/runtime directories; the script skips `.git`, `node_modules`, `vendor`, `volumes`, `cache`, and `logs`, and ignores files containing NUL bytes.
- Always use Bash as the scripting language for shell scripts and command-line automation in this repository.
- Preserve the existing file encoding and formatting apart from line endings.
- Do not execute git commands unless necessary.
- Do not make changes that are not related to the task.