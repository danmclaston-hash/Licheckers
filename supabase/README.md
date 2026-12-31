# Licheckers backend (Supabase)

Everything here belongs to the **Licheckers** project only. It never
touches the SACCO Ledger, FoodFlow or any other project.

## What is here

| Folder | What it does |
|---|---|
| `migrations/` | The tables: accounts, ratings, games, wallet, payments, tournaments. Also the money functions (deposit, withdraw, join, prizes). |
| `functions/notify/` | Sends notifications (friend requests, planned games, sponsors). It makes its own key pair the first time; no key to set. |
| `functions/payments/` | One Edge Function with the payment routes: `options`, `deposit`, `status`, `withdraw`, `callback/<network>`, `reconcile`. |
| `functions/_shared/` | `networks.ts`: countries, networks and number prefixes. `providers.ts`: the MTN and Airtel adapters. `simulator.ts`: a pretend MTN and Airtel for testing. `handlers.ts`: the rules. |
| `tests/` | Tests for the database: money, names, owner pages, deletion. |

## Set it up (once)

1. Create a Supabase project called **licheckers**.
   *Check:* the dashboard shows it as "Active".
2. Link and push the tables:

       supabase link --project-ref <your-project-ref>
       supabase db push

   *Check:* Table Editor shows `profiles`, `wallet_ledger`, `payments`, `tournaments`.
3. Deploy the payment function:

       supabase functions deploy payments --no-verify-jwt
       supabase functions deploy notify --no-verify-jwt

   *Why `--no-verify-jwt`:* the networks' callbacks have no Supabase token.
   Every other route checks the player's token itself.
4. Add secrets in **Edge Functions → Secrets** (type them yourself, never in chat):
   - Airtel: `AIRTEL_CLIENT_ID`, `AIRTEL_CLIENT_SECRET`, `AIRTEL_BASE_URL`
     (`https://openapiuat.airtel.africa` while testing), later `AIRTEL_DISBURSE_PIN`.
   - MTN: `MTN_COLLECTION_KEY`, `MTN_COLLECTION_USER`, `MTN_COLLECTION_SECRET`,
     `MTN_DISBURSE_KEY`, `MTN_DISBURSE_USER`, `MTN_DISBURSE_SECRET`,
     `MTN_TARGET_ENV`, `MTN_CURRENCY`.
5. Give the networks this callback address:
   `https://<project-ref>.supabase.co/functions/v1/payments/callback/airtel`
   (or `/mtn`).
6. Name the owner (exactly one, by hand, in the SQL editor):

       insert into public.owner (user_id)
       select id from auth.users where email = '<owner email>';

   *Why by hand:* no button in the app can make somebody the owner.

The safety net is scheduled by the migrations: payments that got no answer are
asked again every 2 minutes, lost tournaments are refunded every 15 minutes.

*Check it works:* open `https://<project-ref>.supabase.co/functions/v1/payments/options`.
It lists the countries and networks, and `"test": true` while the money is pretend.

## Pretend money and real money

The table `platform` says which of the two is on. New projects start with
pretend money: the wallet talks to `simulator.ts`, which answers like MTN and
Airtel. The last digit of the number decides the answer:

| Number ends in | What happens |
|---|---|
| 0 | refused |
| 8 | paid, after 30 seconds |
| 9 | no answer |
| anything else | paid, after 5 seconds |

To change to real money: set the secrets of step 4, then run
`select public.go_live();` in the SQL editor. It **deletes all pretend
balances, payments and tournaments**, so nobody can cash out pretend money.
Read `docs/PLAN.md`, "Before real money", first.

## Test on your computer

    tools/test_sql.sh "-h localhost -U postgres"     # rules in the database
    cd supabase/functions && deno test --allow-all tests/        # payment routes and networks
