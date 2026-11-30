# Incident Response Guide

## Severity levels and response times
- INFO: no action required.
- WARN: reviewed within 3 business days.
- ERROR: investigated within 1 business day.
- CRITICAL: on-call engineer is paged immediately, first response within 30 minutes.

## CASB specific cases
- Threat intelligence (TI) enrichment service unreachable: decisions made without TI context must be re-evaluated after the service is restored. If the outage lasts more than 1 hour, escalate to the security operations lead.
- DLP engine timeout with a fail-open decision: the affected file must be reviewed manually within 24 hours.
- Sensitive data upload to an unsanctioned application: the event is blocked, the user's manager is informed, and an incident ticket is opened.
