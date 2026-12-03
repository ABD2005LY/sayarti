# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html). From the first release onwards this file is maintained by release-please from the Conventional Commit history ([ADR-0005](docs/adr/0005-github-flow-conventional-commits-and-ci-gates.md)).

## [Unreleased]

### Added

- Project proposal (English and Arabic PDF) and interactive HTML prototype.
- Research reports R1–R4, architecture decision records 0001–0007, requirements, architecture, plan and method documentation.
- Flutter project scaffold with Clean Architecture folders and strict lints.
- Next-service calculation and odometer estimate (MAINT-03, MAINT-04) with unit tests.
- Continuous integration workflow.
- All 14 screens in Flutter with mock data (Milestone 2): splash, onboarding, sign-in and sign-up, role choice, Garage, add car, car details, add service, show QR, workshop home, scan QR, Reminders, Reports, Profile.
- Arabic (right to left) and English, light and dark themes, switchable in Profile.
- Navigation with go_router: owner tabs, workshop pages and role-based redirects.
- Mock repositories with the prototype's demo data behind the domain's repository interfaces (ADR-0009).
