# Waste Circular Economy Standards

> **Status: PROPOSAL.** This README is the first change to the repository and is itself
> being agreed through a pull request. Comment on the PR; once merged, these become the
> working agreement. Change them later with a new PR (or an ADR, see below).

## 1. Purpose

To ensure a successful Waste & Circular Economy Platform and ecosystem common patterns, processes,
ways of working and codified standards are required to be followed, this repository holds them.
This is specifically for INTERNAL systems although it is a public repository. Some of these APIs and
specific endpoints may be made directly or indirectly publicly available. Being consistent earlier
in the process will help as and when this is done.
The aim is that anyone can see **what** was agreed and **why** from the repository history alone.

## 2. Principles

- **Everything through a PR.** No direct commits to `main`.
- **Decisions are written down.** Significant choices are recorded as lightweight ADRs.
- **Small and reviewable.** One concern per PR.
- **Consistent.** Branch names, PR titles and ADR format follow the conventions below.
- **`main` is always the agreed position.** Anything not yet agreed lives on a branch.
- **Clean and tidy** PRs and branches are short lived and deleted once finished with.
- **Human Responsibility** Only humans can contribute, you are responsible and accountable.

## 3. Workflow

```mermaid
flowchart LR
    idea[Idea or issue] --> type{Significant<br/>decision?}
    type -- is ADR --> adr[Branch adr/NNNN-title<br/>write ADR, status Proposed]
    type -- not ADR --> simple[Branch type/short-title<br/>make the change]
    adr --> open[Open PR]
    simple --> open
    open --> review[Review and discussion]
    review -- changes requested --> review
    review -- approved --> squash[Squash merge to main]
    review -- reject --> keep{Worth keeping<br/>for reference}
    keep -- clutter --> delete[Delete branch]
    keep -- useful --> squash
    squash --> delete
    adr -. on merge, is Accepted .-> delete
```

### 3.1 Branches

Branch from an up-to-date `main`. Name branches `<type>/<short-kebab-description>`.

| Type    | Use for                                 | Example                             |
|---------|-----------------------------------------|-------------------------------------|
| `adr`   | A new or superseding decision record    | `adr/0003-use-mermaid-for-diagrams` |
| `docs`  | Standards, guidance, README changes     | `docs/ways-of-working`              |
| `fix`   | Correcting an error in existing content | `fix/typo-in-glossary`              |
| `chore` | Tooling, CI, repository housekeeping    | `chore/add-markdown-lint`           |

Rules: lowercase, hyphen-separated, no personal names, no ticket-only names.

### 3.2 Pull requests

- **Title:** `<type>: <imperative summary>` using the same types as branches, e.g.
  `adr: use mermaid for diagrams`.
- **Size:** one concern per PR. Split unrelated changes.
- **Body:** what changed, why, and anything reviewers should focus on. Link the related ADR
  or issue.
- **Draft first** if you want early feedback; mark ready when you want a decision.
- **Checklist** (copy into the PR body):
  - [ ] One concern, clearly titled
  - [ ] ADR added or updated if this is a significant decision
  - [ ] ADR index updated
  - [ ] Diagrams are Mermaid, in the document that uses them
  - [ ] Links and formatting checked

### 3.3 Review and acceptance

- At least **one approval** from someone other than the author.
- All review conversations resolved before merge.
- The **author** merges once approved, unless the PR says otherwise.
- **Squash merge** only, giving one commit per PR and a linear history. The squash commit
  message is the PR title.
- Delete the branch after merge.
- Disagreement that can't be settled in the PR is escalated to Waste & Circular Economy Tech Leads.

## 4. Architecture Decision Records (ADRs)

ADRs are short Markdown files capturing one decision each. They are deliberately light:
aim for **one page**. We follow the template from [Documenting Architecture Decisions - Michael Nygard](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions.html)

### 4.1 When to write one

Write an ADR when a decision is hard to reverse, affects more than one team or document, or
someone will later ask "why did we do it this way?". If in doubt, write a short one. Typo
fixes and routine content updates don't need one.

### 4.2 Where they live

```text
/adrs/
  index.md               <- the index (section 4.5)
  0000-template-adr.md   <- use "make new" to start
  0001-record-decisions-as-adrs.md
```

Files are named `NNNN-kebab-title.md` with a four-digit, zero-padded sequence number.

### 4.3 Format

See [adrs/0000-template-adr.md](adrs/0000-template-adr.md)

### 4.4 Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Proposed: PR opened
    Proposed --> Accepted: PR approved and merged
    Proposed --> Rejected: PR closed, or merged with status Rejected
    Accepted --> Deprecated: no longer relevant
    Accepted --> Superseded: new ADR replaces it
    Rejected --> [*]
    Deprecated --> [*]
    Superseded --> [*]
```

- **The PR is the discussion.** An ADR is `Proposed` on the branch and set to `Accepted`
  as part of the approved PR, so `main` only ever contains the outcome.
- **Accepted ADRs are immutable** apart from the status line. To change a decision, write a
  new ADR that supersedes the old one and update the old one's status to link to it.
- **Rejected** decisions worth remembering may be merged with status `Rejected` so the
  reasoning isn't lost.
- **Numbering clashes:** if two open PRs claim the same number, the later one renumbers when
  it rebases.

### 4.5 The index

`adrs/index.md` lists every ADR, newest last, and is updated in the same PR that adds
or changes an ADR.

```markdown
| No.  | Title                                  | Status   |
|------|----------------------------------------|----------|
| 0001 | [Record decisions as ADRs](0001-...md) | Accepted |
```

Keeping the index by hand is fine at this scale. If it becomes a burden, automate it with an
ADR of its own.

## 5. Diagrams

Use **Mermaid** in fenced code blocks, in the Markdown file that needs the diagram. GitHub
renders it natively and it diffs as text, so diagram changes are reviewable like any other
change. Avoid binary image files unless Mermaid genuinely cannot express the diagram.

## 6. Proposed first steps after this PR merges

1. Add PR template containing the checklist from section 3.2.
2. Turn on branch protection for `main`: PR required, approvals required, squash merge only,
   linear history, auto-delete branches.

## 7. Developer setup

Install the tools and learn the `make` targets in [docs/developer-setup.md](docs/developer-setup.md).
Run `make lint test` before opening a PR; CI runs the same targets.
