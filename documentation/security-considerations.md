[← Project overview](../README.md) · [Implementation](implementation.md) · [Troubleshooting](troubleshooting.md)

# Security and rollback

**Context.** Keep this lab in the user's context. Do not elevate a script that writes to a user-selected folder. No administrator access, credential or network call is needed for the shortcut exercise. The optional WinGet inspection can contact the configured source.

**Scope.** Package only the intended setup directory. The lab refuses to overwrite different contents. Detection and install compare the same URL, but neither proves a redirect lands on the right service page.

**Rollback.** Remove the pilot assignment before assigning the tested uninstall intent to the same users. Preserve any custom shortcut for manual review. Verify the matching link is gone and the application is no longer required before evaluating reinstall behavior.

## Scope of verification

The bundled test suite uses synthetic inputs and temporary local files. It does not check a live tenant, deploy software or change enterprise settings. The decision table and screenshot were produced for this portfolio. No production export is included.
