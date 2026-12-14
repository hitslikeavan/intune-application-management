[← Project overview](../README.md) · [Implementation](implementation.md) · [Security and rollback](security-considerations.md)

# Troubleshooting guide

A shortcut could exist and still open the wrong destination. On pilot devices, reinstall behavior also differed from a new assignment. Elsewhere, a VPN client looked installed in Company Portal while parts of its installation were missing.

| Symptom | How I would isolate it | Validation |
|---|---|---|
| Edge installation returns 0x80070643 or 1603 | Inspect the installer log and actual browser version. Check for an already serviced package before trying another MSI. | Confirm the correct binary version and independent detection. |
| Adobe patch returns 1642 | Compare target product, architecture, base version and patch applicability. | Test the matching maintenance package on one compatible installation. |
| Pilot reinstall differs from a new user | Compare user and device targeting, assignment intent and leftover detection artifacts. | Capture result for first install, uninstall and reinstall. |
| VPN application appears installed but is incomplete | Check registered package, service, executable and client behavior independently. A shortcut alone cannot validate the package. | Use a supported repair path with the application owner. Root cause remains open. |

## Reproduce the decision

![Annotated synthetic output](../screenshots/lab-results.png)

The VPN example returns success but its independent check is partial. The support link runs in the wrong context. Reissuing the same installation would leave both questions unanswered.

[Inspect the captured rows](../examples/observed.json) · [Open the test cases](../tests/Project.Tests.ps1)

## Historical boundary

The original shortcut installed for a new user while returning pilot devices needed further investigation. Here the lab tests verify repeat installation, detection, removal and preservation of a modified file. The original deployment's overall success rate is unknown.
