# Secret Scanning

MINOVA pilot composite action. Betterleaks 1.10.1, native rules, Linux x64 GitHub-hosted runner. No inputs, no third-party wrapper, no Docker. Copy this directory to `actions/secret-scanning/` in `aero.minova.os.github.workflows`.

## Usage

```yaml
steps:
  - uses: actions/checkout@<reviewed-commit-sha>
    with:
      fetch-depth: 0
      persist-credentials: false
  - name: Secret Scanning
    uses: minova-afis/aero.minova.os.github.workflows/actions/secret-scanning@<reviewed-commit-sha>
    timeout-minutes: 25
  - name: Simulate AI execution
    run: echo 'AI execution permitted'
```

Replace both placeholders with reviewed full commit SHAs. The calling job needs `contents: read`. Do not use `continue-on-error` or `always()` on the AI step. Use a protected workflow and fresh hosted runner; run before any untrusted build or script. Do not provide AI credentials to the scan step.

## Scope and limits

- Scans available Git refs and history, working-tree snapshot, commit messages and annotated tag messages. Shallow checkouts, mismatching event HEAD, connectivity failures, current submodules and worktree symlinks are rejected.
- The caller must guarantee all required remote refs and event OIDs are fetched. Local connectivity does not establish remote completeness. LFS content, nested repositories, historical submodules, extra agent-readable inputs, archives and scanner-specific traversal/detection gaps are not comprehensively covered. Do not use for these cases without additional checks or isolation. Scan any additional skills/configuration separately before AI access. No workspace changes between gate and agent without rechecking.
- The neutral filesystem scan root and explicit policy/ignore options mitigate known repository ignore behavior; this combination still needs an end-to-end test. Git history scans are patch-based, not a proof of every historical blob being scanned. No findings is not a guarantee of secret-free content.
- The binary archive SHA256 is pinned to the upstream release digest. Credential verification is disabled, the scanner environment is minimized, but network access is not technically blocked.
- Only fixed status messages are published. Raw logs and reports are private temporary files, never artifacts. Cleanup on ordinary shell exit is not secure erasure and is not guaranteed on abrupt termination. The gate stops at the first failed scan. A clean JSON report is required for every successful scan.
- This is a pilot, not a production security boundary. Validate the real runner, all four scan paths (including no annotated tags), ignore handling, checkout scope, errors and leak-free logs using synthetic fixtures before enabling Claude.

## Sources

- https://github.com/betterleaks/betterleaks/releases/expanded_assets/v1.10.1
- https://github.com/betterleaks/betterleaks/tree/v1.10.1
