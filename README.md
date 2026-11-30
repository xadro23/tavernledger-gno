# TavernLedger — Gnome Tavern

A Gno realm for a small tavern game: register a patron, earn Quest Coins from check-ins and riddles, and appear on a realm-rendered leaderboard. The application logic and persistent state are Gno, not an off-chain mock API.

## Live deployment and demo

- [Live Onyx testnet tavern board](https://gnoweb.onyx.testnets.gno.land/r/g1g6ysw0rths6kdyaxyf8er9pk3ltms3fkfqda4s/tavernledger)
- [Watch / download the captioned MP4 demo](https://raw.githubusercontent.com/xadro23/tavernledger-gno/master/demo/tavernledger-demo.mp4)
- [Demo file on GitHub](https://github.com/xadro23/tavernledger-gno/blob/master/demo/tavernledger-demo.mp4)
- [Captured commands and unedited outputs](demo/capture.json)
- [Original deployment record](DEPLOY.md)

**Demo format:** a recorded terminal replay assembled from real command outputs, with burned-in explanatory captions. It shows actual local Gno VM gameplay (registration, check-in, correct/wrong answers, local render), passing tests, and separate read-only live testnet queries. It is not a browser recording or a recording of wallet transactions. No chain writes, wallet operations, new deployments, or spending were performed to make these assets.

## What works

- `Register`: a unique address and nickname receive 10 QC; names are trimmed and must be 3–24 bytes.
- `CompleteCheckin`: awards 5 QC, with a 20-hour cooldown.
- `AnswerRiddle`: a correct, case-insensitive, trimmed answer awards 25 QC once per patron per riddle; wrong answers return false and reset the streak.
- `AddRiddle`: restricted to the earliest registered patron (the bartender).
- `GetPatron`, `HasRegistered`, `CanCheckin`, `ListQuests`, `Leaderboard`: read APIs.
- `Render`: Markdown board displaying up to ten leaders and quest metadata. Level is `coins / 50 + 1` using integer division.

QC are internal game points, not transferable tokens or a currency with monetary value.

## Run and reproduce locally

Install the [Gno toolchain](https://github.com/gnolang/gno). Verification used `gno version: v1.8.0`; the checked-in module declares Gno `0.9`.

```sh
git clone https://github.com/xadro23/tavernledger-gno.git
cd tavernledger-gno
gno test -v .
gno test -v -run TestDemoBehavior .
# The older mirrored package is tested from its own directory:
(cd r/tavernledger && gno test -v .)
```

`demo_test.gno` calls the actual realm functions with a test user realm and asserts the resulting state. It restores the state it changes so the original suite remains usable. Its captured local walkthrough shows:

```text
REGISTER: DemoPatron coins= 10 quests= 0 level= 1
CHECKIN: coins= 15 quests= 1 can-checkin= false
RIDDLE: correct= true coins= 40 quests= 2 level= 1
WRONG ANSWER: accepted= false
```

On November 30, 2026 (UTC), the root suite passed all five tests, including the new gameplay walkthrough; the older mirrored package passed its four original tests. Test names do not imply complete coverage: the original validation test only registers a valid user, and comments claiming prior manual testnet checks are historical comments, not verification performed for this demo.

## Read the deployment without a wallet

```sh
gnokey query vm/qrender \
  -data 'gno.land/r/g1g6ysw0rths6kdyaxyf8er9pk3ltms3fkfqda4s/tavernledger:' \
  -remote https://rpc.onyx.testnets.gno.land:443

gnokey query vm/qfile \
  -data 'gno.land/r/g1g6ysw0rths6kdyaxyf8er9pk3ltms3fkfqda4s/tavernledger' \
  -remote https://rpc.onyx.testnets.gno.land:443
```

The recorded read returned an **empty live leaderboard and three quests**: `daily-ale`, `riddle-sphinx`, and `riddle-shadows`. DemoPatron exists only in the local test walkthrough. The RPC status reported `onyx-1`, latest block `1516653`, and `catching_up: false` during capture. The query CLI prints `height: 0`; this is preserved as returned, not presented as the chain's current block height. The deployed `tavernledger.gno` matched the local root source after stripping CLI metadata and outer whitespace. The live gnoweb page also returned HTTP 200 and contained the tavern and quest content.

Deployment recorded in `DEPLOY.md`: November 29, 2026, height `1502887`, transaction `kKgw1AlnNnILzkvjEF6VJowTb3jabh1lb3lNUKCyHb8=`. The generic module path `gno.land/r/tavernledger` is the local package name; the deployed realm uses the full personal namespace shown above.

## Interaction model

The live link is the realm's read-only rendered board, not a custom wallet-connected frontend. The public write APIs require Gno cross-realm calls with the caller realm supplied by the Gno execution model: `Register(cur realm, name string)`, `CompleteCheckin(cur realm)`, `AnswerRiddle(cur realm, questID, answer string)`, and `AddRiddle(cur realm, id, question, answer string)`. Use a compatible Gno transaction client and your own testnet account if you choose to submit writes. Transaction signing/broadcast was deliberately not tested or performed in this verification.

## Limitations and next steps

- Prototype, not audited; no production or financial-security claims.
- Riddle answers are in public source/state. The `Answer` field's old comment saying “never exposed on-chain” is misleading: omission from `ListQuests` does not provide secrecy. This is not a cheat-resistant game.
- No custom wallet UI, no demonstrated live registration/quest transaction, and no patrons at capture time. Local gameplay must not be mistaken for live activity.
- Equal timestamp/coin ties and selection of the first bartender lack an additional explicit tie-break rule. Nicknames/questions are not escaped for Markdown rendering.
- Original tests do not assert every panic path. No load, adversarial, or comprehensive authorization tests were added.
- Root and `r/tavernledger` contain duplicate source copies. This asset update leaves deployed application code and the older mirror unchanged; the new walkthrough is in the root only.
- Testnet availability and state may change or reset. The video and captured JSON are point-in-time evidence, not a live service guarantee.
- These are submission assets only; no hackathon form submission or acceptance is claimed.

## Repository layout

- `tavernledger.gno`, `gnomod.toml`: root realm implementation and module.
- `tavernledger_test.gno`: original tests.
- `demo_test.gno`: reproducible local gameplay walkthrough.
- `r/tavernledger/`: original mirrored package.
- `demo/`: captioned MP4, subtitle text, and captured verification outputs.
- `DEPLOY.md`: historical deployment details.
