# Development Workflow

This document defines the **mandatory** development workflow for all Stovak Swift projects. Claude Code MUST follow these conventions for ALL code changes, commits, pull requests, and releases.

## Branch Strategy

### Primary Branches

- **`main`**: Production-ready code. Protected. No direct commits.
- **`development`**: Active development branch. All work happens here.

### Rules

1. **Always check the checked-out branch and sync `development` first** (`git fetch origin && git checkout development && git pull origin development`)
2. **Develop on a fresh feature/fix/mission branch created from an up-to-date `development` branch** (e.g., `git checkout -b feat/<name>`)
3. **NEVER commit directly to `main`** (and avoid pushing changes directly onto `development` without CI)
4. **Open a Pull Request targeting `development`** so the full CI test pipeline runs on every change before it merges into `development`
5. **Promote `development` → `main` via Pull Request** once ready for release

## Development Cycle

### 1. Cut a Fresh Branch from `development`

```bash
git fetch origin
git checkout development
git pull origin development
git checkout -b feat/<short-name>
```

### 2. Make Changes

Work on your feature branch:
- Write code
- Add tests
- Update documentation (CHANGELOG.md, README.md if needed)

### 3. Commit Changes

When ready to commit:

```bash
git add <files>
git commit -m "$(cat <<'EOF'
<type>: <Short description>

<Detailed description if needed>

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude <noreply@anthropic.com>
EOF
)"
```

**Commit message types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation only
- `test`: Adding or updating tests
- `refactor`: Code restructuring without behavior change
- `chore`: Maintenance tasks (dependencies, config, etc.)
- `perf`: Performance improvements

### 4. Push and Open Pull Request into `development`

Push the feature branch and open a pull request targeting `development` so all CI tests run against the branch:

```bash
git push -u origin feat/<short-name>
gh pr create --base development --head feat/<short-name> \
  --title "<type>: <Description>" \
  --body "$(cat <<'EOF'
## Summary
- <Bullet point summary of changes>

## Test plan
- [ ] <Specific verification steps>

🤖 Generated with [Claude Code](https://claude.com/claude-code)
EOF
)"
```

Queue auto-merge (`gh pr merge <PR_NUMBER> --auto --merge`) so the PR merges into `development` once all required CI checks pass.

### 5. Promote `development` → `main` (Release Gate)

When `development` is ready to promote to `main`:

```bash
gh pr create --base main --head development \
  --title "Development → Main" \
  --body "$(cat <<'EOF'
## Summary
- <Bullet point summary of changes>

## Test plan
- [ ] All CI checks pass on GitHub Actions

🤖 Generated with [Claude Code](https://claude.com/claude-code)
EOF
)"
```

Never auto-merge into `main`; wait for CI to go green and merge manually.

### 5. Wait for CI

- **DO NOT merge** until all CI checks pass
- If CI fails, fix issues on `development` and push again
- PR will automatically update

### 6. Merge Pull Request

When CI is green:

```bash
gh pr merge --merge --delete-branch=false
```

**IMPORTANT**: Do NOT delete the `development` branch after merge!

### 7. Tag and Release

After successful merge:

1. **Pull the merged changes:**
   ```bash
   git checkout main
   git pull origin main
   ```

2. **Tag the merge commit:**
   ```bash
   git tag -a v<VERSION> -m "Release v<VERSION>

   <Summary of changes>

   🤖 Tagged with Claude Code"
   ```

3. **Push the tag:**
   ```bash
   git push origin v<VERSION>
   ```

4. **Create GitHub Release:**
   ```bash
   gh release create v<VERSION> \
     --title "v<VERSION>" \
     --notes "$(cat <<'EOF'
   ## What's Changed
   - <List of changes>

   ## Installation
   ```swift
   .package(url: "https://github.com/<org>/<repo>.git", from: "<VERSION>")
   ```

   🤖 Generated with [Claude Code](https://claude.com/claude-code)
   EOF
   )"
   ```

5. **Return to development:**
   ```bash
   git checkout development
   git merge main
   git push origin development
   ```

## Version Numbering

Follow **Semantic Versioning** (semver):
- **MAJOR.MINOR.PATCH** (e.g., `4.8.0`)
- **MAJOR**: Breaking changes
- **MINOR**: New features (backward compatible)
- **PATCH**: Bug fixes (backward compatible)

### Incrementing Versions

- Breaking changes → Increment MAJOR (e.g., `4.8.0` → `5.0.0`)
- New features → Increment MINOR (e.g., `4.8.0` → `4.9.0`)
- Bug fixes → Increment PATCH (e.g., `4.8.0` → `4.8.1`)

## CI/CD Requirements

### Test Pipeline Structure

SwiftProyecto uses a **parallel test pipeline**:

```
Pull Request / Push to main
    ↓
┌────────────────────────────┐
│  Code Quality              │  ← Lint, file size, print checks
└────────────┬───────────────┘
             ↓
    ┌────────┴────────┐
    ↓                 ↓
┌──────────────┐  ┌──────────────┐
│ macOS Unit   │  │ Integration  │
│ Tests        │  │ Tests        │
│ (swift test) │  │ (CLI smoke)  │
└──────────────┘  └──────────────┘
```

**Key Points:**
- **Code Quality runs first** — gates both test jobs
- **Unit tests and integration tests run in parallel**
- **Integration tests build the CLI** via `make release` and verify `--version`/`--help`
- **All three jobs must pass** before merging

### Before Merging PR

ALL of the following MUST pass:
- ✅ Code quality checks pass
- ✅ macOS unit tests pass
- ✅ Integration tests pass (CLI binary builds and responds to `--version`)
- ✅ No new warnings introduced

### Branch Protection Rules

Configure the following **required status checks** on `main`:

1. **Code Quality**
2. **macOS Unit Tests**
3. **Integration Tests**

### If CI Fails

1. Fix the issue on `development`
2. Commit and push the fix
3. Wait for CI to re-run on the PR
4. Only merge when green

## Emergency Hotfixes

If a critical bug is found in production:

1. Create a hotfix branch from `main`:
   ```bash
   git checkout main
   git checkout -b hotfix/<issue>
   ```

2. Fix the issue and commit

3. Create PR to `main`:
   ```bash
   gh pr create --base main --head hotfix/<issue>
   ```

4. After merge, merge `main` back to `development`:
   ```bash
   git checkout development
   git merge main
   git push origin development
   ```

5. Delete the hotfix branch:
   ```bash
   git branch -d hotfix/<issue>
   git push origin --delete hotfix/<issue>
   ```

## Claude Code Behavior

### Automatic Workflow Adherence

When working on this project, Claude Code will:

1. ✅ **Always verify** current branch before making changes
2. ✅ **Switch to `development`** if on wrong branch
3. ✅ **Never commit directly to `main`**
4. ✅ **Use conventional commit messages** with proper formatting
5. ✅ **Create PRs** following the template above
6. ✅ **Wait for CI** before suggesting merge
7. ✅ **Tag and release** following the version strategy
8. ✅ **Always keep `development` branch** (never delete it)
9. ✅ **Sync `development` with `main`** after releases

### Reminders for Claude

- Check branch: `git branch --show-current`
- If not on `development`, switch: `git checkout development`
- After tagging a release on `main`, ALWAYS sync back to `development`
- The `development` branch is **permanent** - never delete it

## Project-Specific Notes

This workflow applies to:
- **SwiftCompartido**: Shared library for screenplay management
- **SwiftProyecto**: Project/file management library
- **SwiftHablare**: TTS/voice provider library
- **produciesta**: macOS/iOS application

All projects follow the **exact same workflow** for consistency.
