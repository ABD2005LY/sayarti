# ADR-0001: Record architecture decisions

- **Status:** accepted
- **Date:** 2026-11-20

## Context

The instructor assesses the process as well as the product, and the project runs over a full term. Decisions made early (platform, backend, architecture) shape everything later, and the reasons are easy to forget. Research report [R1](../research/01-academic-repository-standards.md) recommends Architecture Decision Records as the lightweight standard for this.

## Decision

Record every significant technical decision as an ADR in `docs/adr/`, numbered in order, using Michael Nygard's format (context, decision, consequences) with an "alternatives considered" section. An ADR is never rewritten after it is accepted; a changed decision gets a new ADR that marks the old one as superseded.

Decisions made during the proposal phase (1–2 November 2026) are recorded with both dates: when they were decided and when they were written down.

## Consequences

- Each ADR links to the research report or requirement that motivated it.
- The examiner can read `docs/adr/` in order to follow how the design evolved.
- Small choices (a widget, a variable name) do not get ADRs; they belong in task notes.
