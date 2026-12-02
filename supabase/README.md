# Licheckers backend (Supabase)

Everything here belongs to the **Licheckers** project only. It never
touches the SACCO Ledger, FoodFlow or any other project.

## What is here

| Folder | What it does |
|---|---|
| `migrations/` | The tables: accounts, ratings, games, wallet, payments, tournaments. Also the money functions (deposit, withdraw, join, prizes). |
| `functions/payments/` | One Edge Function with the payment routes: `deposit`, `status`, `withdraw`, `callback/<network>`, `reconcile`, `providers`. |
| `functions/_shared/` | The network adapters (Airtel, MTN ready; Orange Money and M-Pesa have their place) and the rules. |
| `tests/` | Money tests for the database. |

## Set it up (once)

1. Create a Supabase project called **licheckers**.
   *Check:* the dashboard shows it as "Active".
2. Link and push the tables:

       supabase link --project-ref <your-project-ref>
       supabase db push

   *Check:* Table Editor shows `profiles`, `wallet_ledger`, `payments`, `tournaments`.
3. Deploy the payment function:

       supabase functions deploy payments --no-verify-jwt

   *Why `--no-verify-jwt`:* the networks' callbacks have no Supabase token.
   Every other route checks the player's token itself.
4. Add secrets in **Edge Functions → Secrets** (type them yourself, never in chat):
   - Airtel: `AIRTEL_CLIENT_ID`, `AIRTEL_CLIENT_SECRET`, `AIRTEL_BASE_URL`
     (`https://openapiuat.airtel.africa` while testing), later `AIRTEL_DISBURSE_PIN`.
   - MTN: `MTN_COLLECTION_KEY`, `MTN_COLLECTION_USER`, `MTN_COLLECTION_SECRET`,
     `MTN_DISBURSE_KEY`, `MTN_DISBURSE_USER`, `MTN_DISBURSE_SECRET`,
     `MTN_TARGET_ENV`, `MTN_CURRENCY`.
   - `CRON_SECRET`: any long random text (protects the reconcile route).
   - `PAYMENTS_SANDBOX=true` only while testing with pretend money.
5. Give the networks this callback address:
   `https://<project-ref>.supabase.co/functions/v1/payments/callback/airtel`
   (or `/mtn`).
6. Schedule the safety net (Database → Cron): every 5 minutes call
   `POST .../functions/v1/payments/reconcile` with header `x-cron-secret`.

*Check it works:* open `https://<project-ref>.supabase.co/functions/v1/payments/providers`.
Each network shows `"connected": true` once its keys are set.

## Test on your computer

    tools/test_sql.sh "-h localhost -U postgres"     # money rules in the database
    cd supabase/functions && deno test tests/        # payment routes and networks
