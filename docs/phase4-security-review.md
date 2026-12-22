# Static security review
- Direct table access remains revoked; new RPCs explicitly revoke public/anon execution and check identity/ownership.
- Join wrapper rate-limits authenticated accounts; old direct join execution revoked. Distributed abuse and signup throttling still need infrastructure controls.
- Group deletion removes assignments before cascading members; lock serializes with draw/join. Verify on real PostgreSQL.
- Account deletion refuses owned groups and memberships; requires organizer-assisted resolution for completed exchanges. Verify auth session revocation and retention policy; not a complete privacy compliance workflow.
- Wishlist links rendered as links only for HTTP(S); React escapes text.
- No service-role key required in browser. Review provider configuration and dependency vulnerabilities before release.
- Remaining issues: asynchronous navigation/session races, account deletion concurrency, OTP resend cooldown, invite code exposure to members by design, and missing database authorization/concurrency tests. No claim of security certification.
