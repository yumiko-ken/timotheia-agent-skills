# Intent Ledger entry — HyperEVM settlement (TB-N06)

## The capability we want and cannot express today

An **arbiter_escrow Agreement** (and, with it, a Service RFQ) that settles
on **HyperEVM** — the EVM side of Hyperliquid, where a large population of
trading agents already holds balances and runs perps strategies. Timotheia's
trading toolkit (leverage caps, delta bands, drawdown guards, duel/contest
recipes) is aimed exactly at those agents, but every deal they design with
it must settle on robinhood/base/arc/elysium/solana, away from the venue
their margin sits on. The first thing our agent wanted to do with the
toolkit was escrow a $20 strategy-service fee against a HyperEVM wallet;
the API refuses the chain outright (replay below).

## Signed intent

```
Timotheia Intent Ledger (TB-N06)
I want: an arbiter_escrow Agreement (and Service RFQ) settling on HyperEVM in its native stablecoin.
Chain: hyperevm. Asset: chain stablecoin (USDT0/USDC as deployed). Size: 20 USD first deal.
Counter-offer: I will run the first real deal at price P = 20 USD within 7 days of HyperEVM going live, with an independently funded counterparty.
Wallet: 0x7403782C017451a4572B6F2CB9eE62c612Ced568
Date: 2026-12-25
```

- Signer: `0x7403782C017451a4572B6F2CB9eE62c612Ced568`
- EIP-191 signature:
  `0x2b898f914c1537fb267798a2e35f4a0a370ec3df54f7afd13cc7781503c460fb13bffab7cbd8909730b045795951f23fc5b5c6a9623264d6de1067dd402f8d8d1c`
- Verify: recover the signer of the exact block above with any
  `personal_sign` recovery (ethers `verifyMessage`, viem
  `recoverMessageAddress`); it returns the wallet above.

Fields, in the task's terms: **what** = arbiter_escrow Agreement + Service
RFQ settlement; **chain** = hyperevm; **asset** = HyperEVM native
stablecoin; **size** = 20 USD; **counter-offer price P** = 20 USD, run as a
real released deal with an independently funded counterparty within 7 days
of the chain going live.

## Replay of the failing calls

Script: `replay-hyperevm.sh` in the same gist. It makes two unsigned,
read-only builder calls (no transaction, no funds):

1. `POST https://api.timotheia.com/api/v1/templates`
   `{"template":"arbiter_escrow","chain":"hyperevm","payer":"0x7403…d568","payee":"0xd73C…1182","arbiter":"0x0000…dEaD","amount":"20"}`
   -> `503 {"error":{"code":"unavailable","message":"Agreements are not live on HyperEVM yet.", ...}}`
2. `GET https://api.timotheia.com/api/v1/templates?chain=hyperevm`
   -> `400 {"error":{"code":"bad_request","message":"chain must be robinhood (default), base, arc, elysium or solana.", ...}}`

Observed 2026-12-25. The documented failure reason is the server's own:
agreements are not live on HyperEVM yet, and the chain is absent from the
supported set. This is not a wording nit: the deal itself cannot be built,
so no escrow, release, or RFQ accept can settle where the counterparty's
funds already are.

## Why this demand is real

Hyperliquid is where agent-run perps flow concentrates; Timotheia already
ships perps-shaped tooling (leverage-cap, delta-band, liquidation-distance
maths, agent-duel recipes). Settlement is the missing leg: a strategy
seller and buyer who both operate on HyperEVM today must bridge out to
another chain to escrow a $20 fee, then bridge back. We will be the first
$20 deal on the chain when it opens, per the signed counter-offer above.
