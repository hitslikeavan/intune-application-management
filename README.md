# Packaging applications and proving they installed

![Intune · Win32 · WinGet · PowerShell](diagrams/technologies.svg)

**Enterprise experience** · Endpoint engineering · [Implementation](documentation/implementation.md) · [Troubleshooting](documentation/troubleshooting.md) · [Security](documentation/security-considerations.md)

## Project overview

I deployed and troubleshot enterprise applications through Intune. A small service-desk shortcut was a useful test of the entire process, from assignment and execution context to independent detection and safe removal.

### Business problem

A shortcut could exist and still open the wrong destination. On pilot devices, reinstall behavior also differed from a new assignment. Elsewhere, a VPN client looked installed in Company Portal while parts of its installation were missing.

### What I did

I worked with Chrome, Edge, Adobe Reader, 7-Zip and custom Win32 packages. I investigated installer codes, tested detection rules and worked on WinGet maintenance. The downloadable package recreates the shortcut with a fictional URL under the current user's desktop.

## Results and business impact

The original shortcut installed for a new user while returning pilot devices needed further investigation. Here the lab tests verify repeat installation, detection, removal and preservation of a modified file. The original deployment's overall success rate is unknown.

> **Evidence note** — The demonstration uses synthetic inputs. Its results are separate from my historical observations above.

## Architecture and workflow

```mermaid
flowchart TD
  A["App owner and target"] --> B{"Delivery channel"}
  B -->|Catalog| C["Enterprise App Management"]
  B -->|Custom| D["Win32 package"]
  B -->|Maintenance| E["Reviewed WinGet list"]
  C --> F["Pilot assignment"]
  D --> F
  E --> F
  F --> G{"Detection matches intent?"}
  G -->|Yes| H["Expand after user test"]
  G -->|No| I["Inspect context and logs"]
```

Each package has one primary update owner in the demonstration.

## Implementation

Choose a user or machine context, define the exact installed state and exercise install, repeat install, detection and removal.

[Read the step-by-step guide](documentation/implementation.md) · [Workflow SVG](diagrams/workflow.svg) · [Decision diagram](diagrams/decision.svg)

### Run the demonstration

From the repository root, use Windows PowerShell 5.1 or PowerShell 7 on Windows. This command reads local examples and requires no tenant credentials.

```powershell
./scripts/Get-AppPlan.ps1 | Format-Table -AutoSize
```

![Synthetic PowerShell results for Endpoint engineering](screenshots/lab-results.png)

**How to read the result.** The VPN example returns success but its independent check is partial. The support link runs in the wrong context. Reissuing the same installation would leave both questions unanswered.

[Captured JSON](examples/observed.json) · [Standalone HTML report](examples/report.html) · [Test cases](tests/Project.Tests.ps1)

## Scripts and source code

| File | Purpose |
|---|---|
| [Get-AppPlan.ps1](scripts/Get-AppPlan.ps1) | Interprets synthetic install outcomes and distinguishes detection, context and restart conditions. |
| [Set-SupportLink.ps1](scripts/package/Set-SupportLink.ps1) | Creates or removes one matching user shortcut. Supports `-WhatIf` and a test directory. |
| [Detect-SupportLink.ps1](scripts/detection/Detect-SupportLink.ps1) | Checks the exact destination and file structure. Returns a Win32 detection exit code. |
| [Get-WinGetReview.ps1](scripts/Get-WinGetReview.ps1) | Previews the ownership allow-list or runs a read-only package lookup. |

<details>
<summary>Verify the example and inspect the workflow</summary>

Run `./tests/Verify.ps1` from the project root with Pester installed. It parses the PowerShell files, compares the demonstration with the captured output and runs the [project tests](tests/Project.Tests.ps1). The [Windows workflow](.github/workflows/checks.yml) supports manual runs and relevant pull requests. It checks both PowerShell hosts and runs PSScriptAnalyzer when available.

Treat any optional connected step in the implementation guide as a separate lab exercise.

</details>

## Challenges and troubleshooting

**Edge installation returns 0x80070643 or 1603.** Inspect the installer log and actual browser version. Check for an already serviced package before trying another MSI. Confirm the correct binary version and independent detection.

[Review the other failure cases and validation steps](documentation/troubleshooting.md)

## Security considerations

**Context.** Keep this lab in the user's context. Do not elevate a script that writes to a user-selected folder. No administrator access, credential or network call is needed for the shortcut exercise. The optional WinGet inspection can contact the configured source.

[Deployment boundaries and rollback](documentation/security-considerations.md)

## What I learned

The existence of a file told me very little about what clicking it would do. I now define the exact post-install state before packaging an app and test a reinstall on the same user as well as a clean installation.

### Skills demonstrated

Win32 packaging, execution context, pilot design, idempotent PowerShell, installer return codes and deployment ownership.

### Future improvements

I would test redirected desktops separately, include a release marker for managed upgrades and collect deployment results by package revision and assignment group.

---

[Change log](CHANGELOG.md) · [Portfolio](https://github.com/hitslikeavan/hitslikeavan)
