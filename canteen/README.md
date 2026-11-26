# GOAXIS SmartCanteen — SW-10

The Cloudflare Worker serves https://goaxis.in/canteen and /canteen/* independently of the existing GOAXIS site. Source: worker.js. No real payment is accepted. No credentials are checked into this repository.

## Architecture
- Dedicated Cloudflare D1 database (`goaxis-smartcanteen`), binding `DB`.
- Secrets: `OWNER_EMAIL`, `OTP_SECRET`, `RESEND_API_KEY` (domain-limited sending key). Resend sender: canteen@goaxis.in.
- Same-origin API, server-side session, 10-minute email OTP, staff/admin role checks, idempotent order creation, atomic status transitions, and deduplicated email events.
- Demo session is isolated from live orders; demo staff can manipulate only its own test scope.
- Menu, cart, orders, kitchen, now serving board, analytics, admin, sign-in and about pages. Polling is every eight seconds.

## Test
Open /canteen/login and launch instant demo. Add food, checkout in mock mode, note the token, progress it from Received to Preparing to Ready to Collected in Kitchen, inspect board and analytics. To test live mode, use an authorized email; only test accounts should receive email during evaluation. Verify OTP, receipt, state notifications and admin/staff role permissions separately.

## Known limitations
No real Cashfree transaction, no production inventory quantities, no automated failed-email retry, and no guarantee of production readiness without independent security, responsive and load testing. Keep the canteen Worker route isolated from the site's main payment system.

## Live payment update
The deployed Worker uses the `AXIS` service binding to the existing GOAXIS production Cashfree backend. Apply payment-schema.sql separately. No Cashfree credentials are duplicated. Demo and verified accounts are separate; real orders are generated only after server-side PAID and INR amount checks. Pending orders reconcile when customers or staff open relevant pages; a signed payment webhook is handled by the existing AXIS backend, not directly by the canteen. Paid orders cannot be cancelled through kitchen UI without separate refund handling. Real transactions, mobile hosted checkout and refunds require further tests. Administrators are assigned via database roles and email OTP; the owner secret remains protected.
