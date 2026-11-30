# Access and OAuth Policy

## OAuth grants
- An OAuth grant that has not been used for 7 days is flagged as inactive and the owner is notified.
- An OAuth grant that has not been used for 30 days must be revoked. If the CASB reports a grant older than 30 days that is still active, the security team revokes it manually within 2 business days.
- Exceptions require written approval from the security manager.

## Sanctioned applications
- Only applications on the approved list may be used for company data.
- Access to an unsanctioned application is logged and reviewed within 3 business days.

## Failed logins and MFA
- 5 failed logins within 10 minutes lock the account automatically.
- If the MFA provider is unreachable, users follow the approved fallback procedure. If the outage lasts more than 30 minutes, the on-call engineer is notified.
