# skillmatch

Keep a project's coding-agent skill matched to the Blood compiler it actually pins.

Default-branch Blood docs and skills can be ahead of the installed release. Agents that read those newer files write APIs the pinned compiler does not have. `skillmatch` reads the project pin, finds the matching installed compiler, and copies or links that compiler's bundled skill into the project. `check` fails CI when the installed copy is missing, stale, or locally edited.

Independent project by Njølstad Digital. Not affiliated with or endorsed by Anomaly. Blood is named only to describe compatibility or subject matter.

## What it does

- `check` reports whether each destination matches the selected compiler skill. Exit `0` when current, `1` when missing, stale, or modified, and `2` on usage or environment errors.
- `sync` previews the copy or link. Pass `--apply` to write.
- `remove --apply` deletes only files recorded in `skillmatch` metadata and leaves unrelated files in place.

Compiler selection order:

1. `--compiler PATH` or `--toolchain X.Y.Z`
2. The nearest `workspace.blood` pin, otherwise a standalone root `package.blood` pin
3. The active `blood` on `PATH` or in the install root

The selected compiler must exist and report the expected version. A mismatch is an error.

Skill locations follow the official upgrade guide:

- POSIX: `<toolchain>/share/skill`
- Windows: `<toolchain>/share/blood/skill`

Destinations:

- default: `.agents/skills/blood`
- `--agents`: `.agents/skills/blood`
- `--claude`: `.claude/skills/blood`
- `--dest DIR`: a project-relative or absolute directory

Copy is the default. `--link` creates a symlink to the installed skill. Each copy stores `skillmatch.json` with the compiler version and SHA-256 file hashes. Updates use atomic file replacement. The compiler `LICENSE` is copied so the MIT notice stays with the skill.

## Requirements

- Blood 0.0.29
- Clang 16+ and `lld` (Blood's native linker)

This package uses only the Blood standard library.

## Install

```sh
git clone https://github.com/jnjolstad/skillmatch.git
cd skillmatch
blood build skillmatch.main -o skillmatch
```

## Quick start

From a Blood project pinned to 0.0.29:

```sh
./skillmatch check --project /path/to/project
./skillmatch sync --project /path/to/project
./skillmatch sync --apply --project /path/to/project
./skillmatch check --project /path/to/project
```

The first `check` exits nonzero until `sync --apply` installs the skill. A second `sync --apply` is a no-op rewrite of the same files.

Claude-style layout:

```sh
./skillmatch sync --apply --claude --project /path/to/project
```

## Configuration

| Flag | Meaning |
|---|---|
| `--project DIR` | Project directory. Defaults to `$PWD` or `$CD`. |
| `--compiler PATH` | Compiler executable override. |
| `--toolchain X.Y.Z` | Compiler version override. |
| `--dest DIR` | Destination skill directory. Repeatable. |
| `--agents` | Use `.agents/skills/blood`. |
| `--claude` | Use `.claude/skills/blood`. |
| `--link` | Symlink instead of copy. |
| `--force` | Overwrite locally modified managed files. |
| `--apply` | Write changes. `sync` and `remove` preview otherwise. |
| `--json` | Machine-readable report. |

Install roots:

- POSIX: `$BLOOD_HOME` or `$HOME/.blood`
- Windows: `$BLOOD_HOME` or `%LOCALAPPDATA%\Programs\Blood`

## Safety

- Destination arguments must not contain `..`.
- Relative destinations must stay inside the project after normalisation.
- Destination symlinks that resolve outside the project are refused, except a managed `--link` that points at the selected compiler skill.
- Source symlinks that resolve outside the skill directory are refused.
- Writes refuse to follow a destination file symlink.
- Locally modified managed files are left alone unless `--force` is given.

## Tests

```sh
blood check
blood test
blood lint
sh scripts/build.sh
```

The tests cover pinned and unpinned projects, a missing compiler, a stale skill, POSIX and Windows skill layouts, repeated sync, modified files, symlink attacks, removal, and invalid input.

## Limitations

- Tested with Blood 0.0.29 on Linux x86-64. Other Blood versions are not supported by this release.
- Windows is implemented against the documented `share/blood/skill` layout and is not exercised in this repository's CI.
- `--link` needs symlink support from the host filesystem.
- File hashes use `std.crypto.sha256`, which Blood documents as unaudited. The hashes detect accidental drift; they are not a security boundary.
- `skillmatch` copies the skill that shipped with the selected compiler. It does not download skills from the Blood default branch.
- Current-directory detection uses `$PWD` or `$CD` so the package does not need FFI. Pass `--project` when those variables are unset.

## License

MIT. See [LICENSE](LICENSE).

When `sync --apply` copies a compiler skill, it also copies that compiler's `LICENSE` into the destination so the upstream MIT notice is preserved.
