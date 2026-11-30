# Privileged Access Management (PAM) Runbook

## Credential checkout
- Every credential checkout must have a ticket reference. A checkout without a ticket is a policy violation and must be reviewed within 3 business days.
- Credentials are rotated automatically after each session ends.

## Session limits
- A privileged session may last at most 8 hours. Longer sessions must be closed and the user's manager informed.
- Privileged sessions are allowed only in the approved window: Monday to Friday, 06:00-20:00 UTC.
- A session outside the approved window is a CRITICAL event. The on-call engineer is paged immediately and the session is terminated until approved.

## Failures
- If credential rotation fails, the credentials must be rotated manually within 4 hours.
