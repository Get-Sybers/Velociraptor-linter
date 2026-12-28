# Changelog

All notable changes to this repository are recorded in this file. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Security

- The Velociraptor binary is held to a checksum before it runs: `.github/requirements/velociraptor.sha256` has one for
  each system. The weekly raise writes them with the version.
- The Python tooling is installed from a list with the checksum of every package.

### Added

- The licence: Apache-2.0.
- `SECURITY.md`, which says how to report a vulnerability, and the OpenSSF scan.

### Changed

- The checks of a pull request come from [BalrogsGate](https://github.com/Get-Sybers/BalrogsGate), as in the other
  repositories, beside what the pinned Velociraptor release checks. The Go linter is held to BalrogsGate's Go gate.
- The Go module is `github.com/Get-Sybers/Velociraptor-linter/linter` (was `velociraptor-linter`) and asks for Go 1.27.5
  (was 1.25.0).
