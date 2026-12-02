# Changelog

## 1.0.0 (unreleased)

First version.

- The 4-card group check against your own 3-card groups uses only its
  best three cards and ignores suits, so an equal group is allowed (a
  4-card run 3-4-5-6 may sit under a 3-card run 4-5-6).
- The first player to reach 20 during a round wins, counting group by
  group, not whoever has most points when the round ends.
- When a round ends the match (a special hand, the target, a double run),
  its points show first, then the match result.
- The "First to 20" chip in the top bar no longer gets cut off on phones.
- Equal groups: when two or more players play groups of the same ranks,
  the one who played last of them wins the group (suits no longer
  decide). Same for equal double runs in the last group.
- Special hands: the show window no longer closes after 20 seconds. After
  a show, the others can show theirs or tap Ready; when everyone is
  ready the specials are revealed automatically.
- Special hands are secret until everyone has arranged: the others get no
  popup, no "Showed" badge and no hint, and the player who showed simply
  looks Ready. The specials are revealed when the last player is ready,
  instead of group play starting.
- A new Show icon (a fan of cards with a crown) replaces the sparkle.
- An interstitial ad shows once after a whole match, as the player leaves
  the result (`ADMOB_INTERSTITIAL_ID`, `ADMOB_INTERSTITIAL_ID_IOS`).

- Builds without Firebase settings hide Online play, so the app can be
  released with no Firebase bill (docs/STORE_RELEASE.md, "The free way to
  release").

- Store release prep: iOS app, a real app icon and store graphics, an
  in-app privacy policy (also published with Firebase Hosting), the Play
  app bundle in CI, and docs/STORE_RELEASE.md.
- Rewarded ad: loads in advance, shows a spinner while loading, explains
  "closed early" and "no ad available" separately, asks for consent where
  the law needs it (Settings > Ad privacy choices), and works on iOS. Debug
  builds on web and desktop show a stand-in test ad.
- Online: Rejoin room after the app was closed mid-match; clearer
  "already started" message; per-platform Firebase app ids.
- Bluetooth: Try again after a failed join works; hosting errors are shown;
  hosting asks to make the phone visible; headphones and other gadgets are
  hidden from the list; a hint when Android 11 Location is off; first-time
  pairing connections are retried. Hidden on iPhone.

- Points table: every round's points per player and the totals, from the
  table's top bar and the round and match summaries.
- Cash points (virtual, no money value) for offline matches: start with
  100, +50 for watching a rewarded ad, at least 50 to start a match. At
  the end, 2nd pays the winner 20, 3rd pays 30 and last pays 50.

- Rules engine for 4 players: 13 cards in 3/3/3/4 groups, Teen Patti
  style ranking, sweeps, hand bonuses, instant win, 20-point match. Rules
  that still need confirmation are switches (see docs/GAME_RULES.md).
- Offline play against easy, medium and hard bots, with save and resume.
- Bluetooth play for 2 to 4 phones (one host), with reconnects and a bot
  taking over a seat that does not come back.
- Online play through Firebase: anonymous sign-in, room codes, server
  authoritative Cloud Functions, private per-player views.
- The three 3-card groups are played strongest first and the 4-card
  group last; it must be the weakest group (Ready is refused otherwise).
  3- and 4-card groups rank on one ladder: a 4-card group is named by the
  best hand in it, and a full 4-card color, run or double run beats any
  3-card hand of that kind. Otherwise the fourth card is a spare that
  adds nothing.
- Once everyone is Ready, groups are revealed automatically.
- Special hands are shown from the Show menu while arranging: the player
  picks four of a kind +4, six pairs +6, three trails +9 (each ends the
  round) or all thirteen ranks (wins the match), and the pick is checked.
  Nothing hints at the hand beforehand. Bots show theirs too.
- Table with drag-and-drop or tap-to-swap arranging (single cards or
  whole groups), suggestions, undo, sort, animations, sounds, music and
  haptics.
- Four table themes, four card backs, three music tracks, three sound
  styles, English and Nepali, reduced motion, and a switch to hide
  Suggest. Bots get random names each game.
- Dealing animation: the deck is riffled, then cards arc to each seat
  and land in your hand one by one.
- Tests for the engine, bots, offline matches, the Bluetooth protocol,
  screens, the table, engine parity, security rules and a full online
  match in the Firebase emulators.
