# Secret Scanning

MINOVA pilot composite action. Betterleaks 1.10.1, native rules, Linux x64 GitHub-hosted runner. No third-party wrapper, no Docker.
The calling job selects the runner. Use `ubuntu-24.04` (Linux x64).

## Usage

By default, the action scans a snapshot of the files in the Git index. A shallow checkout is sufficient.

```yaml
jobs:
  review:
    runs-on: ubuntu-24.04
    permissions:
      contents: read
    steps:
      - uses: actions/checkout@<reviewed-commit-sha>
        with:
          fetch-depth: 1
          persist-credentials: false
          submodules: false
      - name: Secret Scanning
        uses: minova-afis/aero.minova.os.github.workflows/actions/secret-scanning@<reviewed-commit-sha>
      - name: Simulate AI execution
        run: echo 'AI execution permitted'
```

Replace both placeholders with reviewed full commit SHAs. Do not use `continue-on-error` or `always()` on the AI step. Use a protected workflow and fresh hosted runner; run before any untrusted build or script. Do not provide AI credentials to the scan step.

### Optional history scan

Set `scan-history` to `'true'` to scan available Git history after the snapshot passes. The default is `'false'`. Other values fail the step. History cleanup is a separate operation.

```yaml
- uses: actions/checkout@<reviewed-commit-sha>
  with:
    fetch-depth: 0
    persist-credentials: false
- uses: minova-afis/aero.minova.os.github.workflows/actions/secret-scanning@<reviewed-commit-sha>
  with:
    scan-history: 'true'
```

## Finding locations

Findings fail the step and produce GitHub error annotations with the repository-relative file path, start line and rule ID. History annotations also include the commit SHA. Check that revision when the file has changed or disappeared. GitHub may limit visible annotations, so check the step log as well.

The action omits annotations with invalid or unsafe metadata. It never prints the report's secret, match, code snippet or commit message fields. File names are visible in logs, so keep sensitive values out of paths.

## Scope and limits

- Both modes require HEAD to match the event SHA. History scanning also rejects shallow checkouts and Git connectivity failures. Each Betterleaks invocation has a 300-second timeout.
- The snapshot skips symlinks and submodule contents. History can include changes to symlink paths. Commit and tag messages have no dedicated scan. Untracked files and unstaged changes are outside the snapshot. Keep any later AI access within the scanned scope.
- The caller must guarantee all required remote refs and event OIDs are fetched. Local connectivity does not establish remote completeness. LFS content, nested repositories, historical submodules, extra agent-readable inputs, archives and scanner-specific traversal/detection gaps are not comprehensively covered. Do not use for these cases without additional checks or isolation. Scan any additional skills/configuration separately before AI access. No workspace changes between gate and agent without rechecking.
- The neutral filesystem scan root and explicit policy/ignore options mitigate known repository ignore behavior; this combination still needs an end-to-end test. Git history scans are patch-based, not a proof of every historical blob being scanned. No findings is not a guarantee of secret-free content.
- The binary archive SHA256 is pinned to the upstream release digest. Credential verification is disabled, the scanner environment is minimized, but network access is not technically blocked.
- Only status messages and filtered annotations are published. Raw logs and reports are private temporary files, never artifacts. Cleanup on ordinary shell exit is not secure erasure and is not guaranteed on abrupt termination. The gate stops at the first failed scan. A clean JSON report is required for every successful scan.
- This is a pilot, not a production security boundary. Validate the real runner, both scan paths, symlink and submodule handling, ignore handling, checkout scope, errors and leak-free logs using synthetic fixtures before enabling Claude.

## Sources

- https://github.com/betterleaks/betterleaks/releases/expanded_assets/v1.10.1
- https://github.com/betterleaks/betterleaks/tree/v1.10.1
