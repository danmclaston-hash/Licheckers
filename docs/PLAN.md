# Licheckers: what is done and what comes next

Updated 31 December 2026. Work from top to bottom. One phase is finished when its
"Done when" line is true. Then tick it and start the next one.

## 1. Where we are

| Part | State |
|---|---|
| Play on one phone, against the computer, lessons, puzzles, 9 variants | Works |
| Online games, ratings, chat, accounts, Google sign-in | Works. Three full games were played with a friend on 31 December. No rated game between real people yet |
| Tournaments: enter, share the link, reminders, play, break, final table, cancel | Works with robot players, also with a slow database and a restart in the middle (`tools/rehearsal/run.sh`, 1 January). No event with real people yet |
| Places: a third board view (village bench, boda stage, veranda at night, study desk) with its own board, pieces, light and sound. Pictures: tools/places | Works. Not yet tried on a cheap phone |
| My games: games on this device and online games in one list, on every device | Works |
| Wallet: country code, network, add money, take money out | Works with **pretend money**. Only the network keys are missing |
| Owner pages, free tournaments for the owner, reports, cheating hints | Works |
| Unique player names, delete account after 10 days | Works. The emails wait in the database until Brevo is connected |
| Talking, only after both players say yes: hold to talk live, radio call, or open conversation. Each player chooses | Works between two browsers (1 January). Not yet tried on two phones. At most 40 games have live sound at one time |
| Live games and tournaments survive a new release or a crash | Works |
| 8 piece sets, 13 boards, view from above and 3D view | Works |
| Friends, games now or at a time, browser notifications, leaderboard | Works |
| Advertising: the host designs it on the real game page (logo or words on the pieces, piece colours, a soft picture, one or two brands), pays UGX 120,000 + 40,000 (pieces) + 20,000 (picture) for it, and the owner sees the real look before approving | Works. No real host yet |
| Lessons and rules for each of the 9 games; everybody starts with Russian | Works |
| Invite links: a waiting room that stays open for 24 hours, also when the app closes | Works |
| Games in a row: colours swap every game, the points add up | Works |
| Live games: watch with the permission of both players, tournaments always open (20 seconds late with an entry fee), a chat for the people watching | Works |
| Profile: picture, public page, password, the list of your devices, deactivate or delete | Works. Emails for a new address or a forgotten password need Brevo (phase C) |
| Security: the old password is always needed for a new one; leaked passwords are refused; a new payout number needs a fresh proof; the owner pages ask for it once a day; a message on your phones after each such change | Works |
| Reported names and pictures: owner pages, Pictures | Works |
| Notifications in the Android app | **Not built.** Needs a Firebase project |

### Bugs found and fixed on 31 December

1. A host could set prize shares such as 300% and -200% and take more than the pool.
2. Players could take their fee back after the tournament had started.
3. A restart of the server gave the players' fees to the host. Tournaments now survive a restart.
4. A withdrawal without an answer was refunded, although the network may have paid it: money twice. It now waits for a clear answer.
5. A deposit that was paid late was lost. It is now added.
6. The app could start a withdrawal in the database without anything being sent.
7. MTN's answer (sent as PUT) was not read.
8. A cancelled tournament game let a player avoid a strong opponent.
9. Pretend money could become real money. `go_live()` now erases all pretend money first.

## 2. Next phases

### Phase A: prove it (this week, no new features)
- [x] Two people play one full online game.
- [ ] A tournament with 4 people.
- [ ] Install the signed Android app on a real phone. Try the three ways to talk between two phones.
- [ ] Run the `break-it` skill on sign-up, wallet, friends and tournaments.

*Done when:* the game is in both histories, and nothing on the break-it list is red.

### Phase B: the Android app
- [ ] Firebase project, so a closed Android app also gets notifications.
- [ ] Public download page, then the Play Store.

### Phase C: growth
- [ ] Advertising: decide what happens with the money when an approved tournament is cancelled because too few players came. Today it does not come back (the brand was already seen in the list).
- [ ] Other currencies for entry fees. One tournament has one currency; the payment company changes the money, never the app.
- [ ] Brevo with your own domain: confirm email, change email, forgotten password, the deletion emails. Then switch "Confirm email" on. Build the app with `EMAILS=true` and take the rules for new accounts and for a new email out of the trigger `guard_sign_in`.
- [ ] The server compares every prize winner with the engine before the prize is free.
- [ ] More than about 500 players at the same moment: give each game its own room object on Cloudflare (see the load test).

### Load test, 31 December 2026
`server/tool/load_test.dart`, the real Worker on one small computer, never the live site:

| Players at once | Moves a second | 95% of moves passed on in | Errors |
|---|---|---|---|
| 100 | 40 | 2 ms | 0 |
| 1,000 | 399 | 1 ms | 0 |
| 2,000 | 799 | 22 ms | 0 |

Speed is not the limit. **Memory is:** it grew by about 0.25 MB for each player, and Cloudflare gives one object 128 MB. The database was not part of this test.

## 3. Payments

**Start:** MTN MoMo and Airtel Money directly. The code for both is ready. You only add keys.
**Grow:** pawaPay. One connection for 24 African markets, so no new code per country. It needs a registered company and costs about 1% plus the network's fee. Ask them for a written price.
**Do not** connect each network in each country yourself. Every country has its own contract, papers and tests.

How the money moves:

1. The app asks our server. The server writes the payment down, then asks the network.
2. The player approves with the PIN on their own phone.
3. The network calls us back. We do not trust the call: we ask the network again, then add the money once.
4. No answer: we ask again every 2 minutes. We never guess.

Every player has an own account book. A balance is always the sum of its lines, never a number that somebody can change.

### Before real money
- [ ] Register the company. MTN and Airtel ask for it.
- [ ] **A gaming lawyer.** Entry fee plus cash prize is probably regulated in Uganda (Lotteries and Gaming Act 2016). A licence can cost more than UGX 100 million, and the legal age is 25. Start with **free entry and prizes paid by a sponsor**, and let the lawyer confirm it.
- [ ] Register with the Personal Data Protection Office. Let the lawyer read `privacy.html` and add a contact address.
- [ ] Test keys from MTN and Airtel, then one real payment of UGX 500 in and out on each network.
- [ ] Confirm email on. Then `select public.go_live();`

## 4. Advertising: choose before we write code

| Idea | Who pays | My advice |
|---|---|---|
| **1. Title sponsor.** The whole tournament has the brand's look, and the brand pays the prizes | Telecoms, banks, drinks, phone shops | **Do first.** It also solves the entry-fee law problem |
| **2. School and campus cup.** University against university, one sponsor | Banks, telecoms, universities | **Do second.** Brings players in groups |
| **3. Prize in kind.** Airtime, data, a phone, a meal | Shops and telecoms | Good. Cheaper for them than cash |
| **4. Sponsored puzzle of the day.** "Today's puzzle by ..." | Small local shops | Good. Easy to sell each day |
| **5. Watch a video, get a hint or a lesson** | Ad networks | Later, over about 10,000 daily players. Pays little in Uganda |
| **6. Banners and full-screen videos during a game** | Ad networks | **Never.** Players leave, and it breaks fair time |

Rules: a sponsor never sees names, numbers or games. No betting, alcohol or tobacco where children play. Sell with proof: views, taps, players.

Built: the title sponsor (1). The same look works for the campus cup (2).
Decide: is UGX 15,000 for a sponsor right? For a title sponsor it is far too low. Sell the event, not the logo.

## 5. Cheating

No system proves cheating from one game. Ours works in 4 steps:

1. **Collect:** every move, the thinking time, reports.
2. **Hints for the owner:** almost equal thinking time, wins nearly everything, always the same opponent, reported.
3. **Compare:** one tap compares the games with our engine.
4. **A person decides:** pause the account. Prizes wait 24 hours, so there is time.

Next: the server compares every prize winner by itself before the prize is free. For big prizes: camera or a real room.
Weak point: checkers has many forced moves, and strong players find them. So one hint alone is never enough to punish.

Same points: no two players share a place. Order: points, strength of opponents, wins against strong players, number of wins, who reached the score first, who joined first.

## 6. Waiting for you

- [ ] Section 4: the price for a sponsor
- [ ] A Firebase project for Android notifications
- [ ] Test the Android app
- [ ] MTN (momodeveloper.mtn.com) and Airtel test keys: type them in Supabase, never in a chat
- [ ] Company, lawyer, data protection office
- [ ] A person who speaks Luganda reads the Luganda texts

## If the owner cannot open the owner pages

Nobody can lock the owner out for good. Two ways back in, and neither needs the app's password:

1. Sign in with Google again (danmclaston@gmail.com). Google is the proof.
2. In Supabase, open the SQL Editor and run `update public.owner set ask_again = null;`. Now the owner pages never ask again. Put it back with `update public.owner set ask_again = '24 hours';`.
