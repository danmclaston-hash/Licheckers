# Licheckers: what is done and what comes next

31 December 2026. Work from top to bottom. One phase is finished when its
"Done when" line is true. Then tick it and start the next one.

## 1. Where we are

| Part | State |
|---|---|
| Play on one phone, against the computer, lessons, puzzles, 9 variants | Works |
| Online games, ratings, chat, tournaments, accounts, Google sign-in | Works, but never played by two real people yet |
| Wallet: country code, network, add money, take money out | Works with **pretend money**. Only the network keys are missing |
| Owner pages, free tournaments for the owner, reports, cheating hints | Works |
| Unique player names, delete account after 10 days | Works. The emails wait in the database until Brevo is connected |
| Drag and drop together with tapping | Works |
| Sponsor theme in online tournaments, friends, planned games, notifications, voice, new pieces | **Not built** |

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
- [ ] Two people play one full online game. Then a tournament with 4 people.
- [ ] Install the signed Android app on a real phone.
- [ ] Run the `break-it` skill on sign-up, wallet and tournaments.
- [ ] Live games survive a new release (today only tournaments do).

*Done when:* the game is in both histories, and nothing on the break-it list is red.

### Phase B: friends and planned games
- [ ] Find a player by name (the search in the database is ready). Send, accept, refuse, block.
- [ ] Ask a friend for a game now, or at a time. Both see their own local time.
- [ ] Notifications: 10 minutes before, and at the start. Web Push for the site, Firebase for Android. The player must allow them.

*Done when:* a friend with a closed app gets the notification and opens the game with one tap.

### Phase C: sponsors (choose from section 4 first)
- [ ] Sponsor sends name, link, logo and colour. **The owner approves it** before anybody sees it.
- [ ] Inside that tournament the whole app takes the sponsor's colour and picture. Outside, the app is normal. Text must stay readable.
- [ ] Count views and taps, and give the sponsor a report.

### Phase D: pieces and boards
- [ ] Skill: `make-3d`, with the renderer in `tools/logo3d`. First a picture with 4 piece sets and 4 boards. The owner chooses. Then build.
- [ ] 2D (flat, very clear) and 3D-looking (rendered once, used as pictures, so cheap phones stay fast).
- [ ] A king must be clear from its shape, not only from its colour.

### Phase E: hold to talk
- [ ] Only in tournaments and games between friends, never on one shared phone.
- [ ] The other player must say yes first, and can mute, block and report. Off for players under 18.
- [ ] WebRTC, with a paid relay (TURN) for networks that block direct calls. Sound is never recorded.

### Phase F: growth
- [ ] Brevo with your own domain: confirm email, new password, the deletion emails. Then switch "Confirm email" on.
- [ ] Leaderboards, a public download page, Play Store.
- [ ] Load test on a copy (100, 500, 1,000 players). **No load test was done yet.**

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

Decide: which of 1 to 4 do we build, and is UGX 15,000 for a sponsor right? For a title sponsor it is far too low. Sell the event, not the logo.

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

- [ ] Section 4: choose the advertising ideas
- [ ] Play one online game with a friend, and test the Android app
- [ ] MTN (momodeveloper.mtn.com) and Airtel test keys: type them in Supabase, never in a chat
- [ ] Company, lawyer, data protection office
- [ ] A person who speaks Luganda reads the Luganda texts
