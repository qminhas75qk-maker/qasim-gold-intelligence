# Data Sources & Method — Qasim Gold Intelligence v1.0

Everything is free, public, and needs **no API key**. If a source fails,
the app shows "unavailable" plus the last successful update time.
**No data is ever invented.**

## Sources

| Data | Source | Endpoint | Freshness / limits |
|---|---|---|---|
| Spot XAU price | Gold-API.com | `api.gold-api.com/price/XAU` | ~30s updates, CORS-enabled. Reference price, not a broker quote. App refreshes every 35s. |
| Chart candles, 24h stats, volume/activity proxy | Binance public data (PAXG/USDT) | `data-api.binance.vision/api/v3/klines`, `/ticker/24hr` | Live, CORS-enabled. PAXG = tokenised gold backed 1:1 by physical gold; a close **proxy**, small differences vs broker XAUUSD are normal. |
| News headlines | GDELT DOC API | `api.gdeltproject.org/api/v2/doc/doc` | Global news index, last 4 days, 4 category queries (gold / Fed & rates / USD & economy / geopolitics & oil). Free rate limit ≈ 1 request / 5s, so queries run sequentially and results are cached ~15 min in localStorage. Headlines are deduplicated and relevance-filtered by keywords. |
| Economic calendar | Forex Factory weekly feed | `nfs.faireconomy.media/ff_calendar_thisweek.json` (+ next week) | USD events + holidays; forecast/previous/actual shown exactly as published. The feed sends **no CORS headers**: it loads directly in the Android APK; in a desktop browser the app tries a free public proxy fallback and otherwise links to forexfactory.com/calendar instead of inventing events. |
| USD basket (proxy) | Frankfurter (ECB reference rates) | `api.frankfurter.dev/v1/<range>?base=USD&symbols=EUR,GBP,JPY,CHF,CAD,AUD` | Daily ECB reference rates. Geometric-mean basket vs six currencies. A proxy for dollar strength, **not** the official DXY. |
| Treasury yields | FRED (St. Louis Fed) | `fred.stlouisfed.org/graph/fredgraph.csv?id=DGS10/DGS2/DFII10` | Daily 10Y, 2Y and 10Y real yield, ~1 business-day lag. No CORS headers — same handling as the calendar. |
| Market status / sessions | Computed in-app | UTC clock | Indicative spot hours (Sun 23:00 – Fri 22:00 UTC), Asian/London/New York sessions, major holiday dates, holiday low-liquidity warnings. Broker hours may differ. |

## Volume honesty

Spot XAUUSD is a decentralised OTC market: **there is no single reliable
global buy/sell volume**. The app therefore shows Binance PAXG volume,
traded value, trade count and *taker-buy share* (aggressive buying share)
as clearly-labelled proxies.

## Technicals

RSI(14), MA20/MA50, ATR(14), trend and 60-candle support/resistance are
calculated in-app from the returned PAXG candles only.

## News interpretation (transparent rules)

Headlines, sources, times and links are **facts** from GDELT.
"Why it may matter", impact label (potentially bullish/bearish/neutral)
and horizon are **automated keyword interpretation**: lists of phrases
(e.g. "rate cut", "safe haven", "dollar surges", "yields rise") add or
subtract points. The detected keywords are shown on each item so the
reasoning can be checked. Keywords can misread context — always open
the original article.

## Bias engine (transparent rules)

Weighted factor scores, each −2…+2:

- Trend (1h price vs MA20/MA50) — weight 1.4
- 24h price direction (proxy) — 1.0
- USD basket daily change (inverse) — 1.1
- US 10Y yield change (inverse) — 1.0
- US 10Y real-yield change (inverse) — 0.8
- News-flow aggregate keyword score (48h) — 0.9
- RSI momentum (extremes fade) — 0.8
- Taker-buy pressure (proxy) — 0.6

Score ≥ +0.35 → Bullish Bias; ≤ −0.35 → Bearish Bias; otherwise
Neutral / Mixed. **Confidence** (capped at 85%) reflects factor
agreement and data completeness, reduced near high-impact events and
when the market is closed. It is *not* a probability of price moving
that way. Every factor is listed under "Why?" with its values.

## AI analyst section

Generated inside the app by rules from the same live data — **not** a
live large-language model. It organises facts and interpretation into
plain English and says so in the UI.

## Privacy

No accounts, no analytics, no tracking. The only storage is a local
cache (last good news/calendar/prices) in the browser/app so the app
can open offline and show timestamps honestly.
