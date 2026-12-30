# Repository security

Never put credentials, recovery codes or private keys in source, documentation, Git URLs, issues or chats. Use Git Credential Manager for HTTPS authentication. Enable two-factor authentication on GitHub and store recovery codes outside the project.

## Local checks

Review the contents of `.githooks/` before enabling hooks or accepting changes to them. Git executes these files with your local privileges. This project targets Git for Windows with Node.js on PATH.

Run the following checks from the repository root in PowerShell:

```powershell
git config --show-origin --get-all core.hooksPath
node .githooks/pre-push --check
```

If a hooks path is already configured or a pre-push hook exists in the default hooks directory, integrate the checks with the existing hooks first. Otherwise, after a successful check, enable the hook for this clone:

```powershell
git config --local core.hooksPath .githooks
git config --get core.hooksPath
```

The manual check covers HEAD and its history. The automatic hook checks the full history of the refs being pushed, including commit messages, annotated tags, filenames and binary content. Uncommitted files are outside both scans. Detection is pattern-based and cannot identify every secret. The check blocks on errors, shallow clones and batches exceeding its 128 MiB buffer. No file contents are sent to a scanning service.

Review the destination and outgoing commits before publishing. Enable GitHub push protection as an independent server-side safeguard. Local hooks can be bypassed and do not transfer their activation to new clones.

## If a check fails

Stop the push and investigate locally. Do not copy matched credentials into reports. If a credential was exposed, revoke or rotate it with its provider first. Removing it in a later commit leaves the earlier version in history.
