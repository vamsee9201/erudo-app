# Erudo — Technical Architecture Document

**Version:** 1.0  
**Date:** May 2026  
**Platform:** iOS (SwiftUI, iOS 17+)  
**Backend:** Firebase (Auth + Firestore)

---

## 1. Overview

Erudo is a native iOS app that delivers a calm, swipeable vertical feed of short insight cards. Users read cards, save favorites, like content via double-tap, open deep dives for extended reads, and track their reading progress through XP, streaks, and activity metrics.

**Tech Stack:**

- **Frontend:** Swift + SwiftUI (iOS 17+ / deployment target 26.2)
- **Auth:** Firebase Authentication with Google Sign-In
- **Database:** Cloud Firestore (named database: `erudoapp`)
- **Persistence:** Firestore with unlimited local cache (offline-first)
- **Package Manager:** Swift Package Manager (SPM)

**Dependencies (SPM):**

- `firebase-ios-sdk` — FirebaseCore, FirebaseAuth, FirebaseFirestore, FirebaseAnalytics
- `GoogleSignIn-iOS` — Google OAuth

---

## 2. Architecture Diagram

```
┌──────────────────────────────────────────────────────────────┐
│                        erudoApp                              │
│   FirebaseApp.configure()                                    │
│   ├─ AuthService     (Firebase Auth + Google Sign-In)        │
│   └─ CardsStore      (listens to /cards collection)          │
└──────────────────────────────────────────────────────────────┘
                              │
                              ▼
                ┌───────────────────────────┐
                │        AuthGate           │
                │   auth.uid == nil?        │
                └───────────────────────────┘
                     │              │
                NO ──┘              └── YES
                │                       │
                ▼                       ▼
          ┌──────────┐    ┌──────────────────────────────────┐
          │ SignIn   │    │     UserSession(uid)              │
          │ View     │    │  ┌────────────────────────────┐  │
          └──────────┘    │  │  CardStateStore             │  │
                          │  │  → /users/{uid}/cardState   │  │
                          │  ├────────────────────────────┤  │
                          │  │  StatsStore                 │  │
                          │  │  → /users/{uid}/stats/main  │  │
                          │  ├────────────────────────────┤  │
                          │  │  XPService                  │  │
                          │  │  → writes cardState + stats │  │
                          │  ├────────────────────────────┤  │
                          │  │  ErudoTimeTracker           │  │
                          │  │  → /users/{uid}/usage/main  │  │
                          │  └────────────────────────────┘  │
                          └────────────────┬─────────────────┘
                                           │
                                           ▼
                                    ┌────────────┐
                                    │  RootView  │
                                    │ Feed +     │
                                    │ Profile    │
                                    └────────────┘
```

---

## 3. View Hierarchy

```
AuthGate
├─ SignInView (if unauthenticated)
└─ RootView (if authenticated)
   ├─ TopIndicator ("FEED" / "PROFILE" with red underline)
   ├─ Tab 0: FeedScreen
   │  ├─ FeedView (vertical paged ScrollView)
   │  │  └─ CardView (repeated, one per card)
   │  │     ├─ Archetype tag + Feedback button (top)
   │  │     ├─ Headline (serif)
   │  │     ├─ Body paragraphs (serif)
   │  │     ├─ Double-tap gesture → FlyingHeartView
   │  │     └─ Clipped with bottom padding for action bar
   │  ├─ ActionRow (pinned bottom, 5 icons)
   │  │  ├─ Save (bookmark)
   │  │  ├─ Deeper (book) → DeepDiveView sheet
   │  │  ├─ Skip (chevron.down)
   │  │  ├─ Like (heart)
   │  │  └─ Share (square.and.arrow.up) — placeholder
   │  ├─ DeepDiveView (sheet)
   │  └─ FeedbackSheet (sheet)
   └─ Tab 1: ProfileView
      ├─ Rank section (Scholar, 412 XP → 500)
      ├─ Saved row → SavedView (sheet)
      ├─ Streak section
      ├─ ReadingTimeSection (today/week + goals)
      ├─ ContributionGridView (52-week heatmap)
      ├─ Stats grid (2×2: cards read, saved, deep dives, streak)
      └─ Sign out button
```

---

## 4. Data Models

### Card (read-only catalog)

| Field | Type | Description |
|-------|------|-------------|
| `documentID` | `String?` | Firestore document ID (auto-decoded via `@DocumentID`) |
| `order` | `Int` | Sort position in feed (0-indexed) |
| `archetype` | `String` | Category tag (e.g., "COUNTERINTUITIVE") |
| `headline` | `String` | Card title |
| `bodyParagraphs` | `[String]` | Main content, joined with `\n\n` for display |
| `sourcesText` | `String` | Citation line (stored but not displayed in current build) |
| `topicTags` | `[String]` | Topic keywords for future filtering |
| `deepDiveBodyParagraphs` | `[String]?` | Extended content (~600-900 words), nil for ~80% of cards |

**Computed:** `id`, `archetypeKind`, `bodyText`, `deepDiveText`, `hasDeepDive`

### CardState (per-user, per-card)

| Field | Type | Description |
|-------|------|-------------|
| `isSaved` | `Bool` | In user's saved list |
| `savedAt` | `Date?` | When saved |
| `isLiked` | `Bool` | Double-tap liked |
| `seenAt` | `Date?` | First view timestamp |
| `deepDiveOpenedAt` | `Date?` | First deep dive timestamp |

**Default:** `CardState.empty` (all false/nil) for unread cards

### UserStats

| Field | Type | Description |
|-------|------|-------------|
| `totalXP` | `Int` | Cumulative experience points |
| `currentStreak` | `Int` | Current consecutive-day reading streak |
| `longestStreak` | `Int` | All-time best streak |
| `lastReadDate` | `Date?` | Last calendar day a card was read |

**Computed:** `rank` (Reader/Student/Scholar/Polymath), `progressToNextRank`

### Archetype (enum)

Six card categories:

- `COUNTERINTUITIVE`
- `HIDDEN ASSUMPTION`
- `UNEXPECTED CONNECTION`
- `HISTORICAL ANTECEDENT`
- `SCALE SHIFT`
- `MECHANISM EXPLAINER`

### FeedbackCategory (enum)

Four user-reportable issues:

- Wrong claim or factual error
- Voice feels off
- Boring or didn't land
- Inappropriate

---

## 5. Firestore Database Schema

**Database name:** `erudoapp`  
**Cache:** Unlimited persistent cache (offline-first)

```
erudoapp (Firestore database)
│
├── /cards/{cardId}                          ← SHARED catalog
│   ├── order: Int
│   ├── archetype: String
│   ├── headline: String
│   ├── bodyParagraphs: [String]
│   ├── sourcesText: String
│   ├── topicTags: [String]
│   └── deepDiveBodyParagraphs: [String]?
│
└── /users/{uid}                             ← PER-USER private
    ├── displayName: String
    ├── email: String
    ├── photoURL: String
    ├── createdAt: Timestamp
    ├── lastSeenAt: Timestamp
    │
    ├── /cardState/{cardId}                  ← Interaction state
    │   ├── isSaved: Bool
    │   ├── savedAt: Timestamp?
    │   ├── isLiked: Bool
    │   ├── seenAt: Timestamp?
    │   └── deepDiveOpenedAt: Timestamp?
    │
    ├── /stats/main                          ← XP + streaks
    │   ├── totalXP: Int
    │   ├── currentStreak: Int
    │   ├── longestStreak: Int
    │   └── lastReadDate: Timestamp?
    │
    ├── /feedback/{autoId}                   ← User feedback
    │   ├── cardId: String
    │   ├── category: String
    │   └── recordedAt: Timestamp
    │
    └── /usage/main                          ← Reading time
        ├── days: { "yyyy-MM-dd": Int }
        ├── dailyGoalSeconds: Int
        ├── weeklyGoalSeconds: Int
        └── lastUpdatedAt: Timestamp
```

### Security Rules

- `/cards` — read: any authenticated user; write: admin only
- `/users/{uid}/**` — read/write: owner (uid match) only
- `/users/{uid}/feedback` — create: owner only (no updates/deletes)
- Everything else: deny all

---

## 6. Authentication Flow

1. App launches → `FirebaseApp.configure()`
2. `AuthService` installs `Auth.auth().addStateDidChangeListener`
3. If no current user → `AuthGate` shows `SignInView`
4. User taps Sign In → `GIDSignIn.sharedInstance.signIn(withPresenting:)`
5. Google returns OAuth tokens → `GoogleAuthProvider.credential(withIDToken:accessToken:)`
6. `Auth.auth().signIn(with: credential)` → Firebase Auth creates/returns user
7. `AuthService.ensureUserDoc()` writes/merges user profile to `/users/{uid}`
8. Auth state listener fires → `AuthGate.handle(uid:)` creates `UserSession(uid:)`
9. `UserSession.start()` activates all Firestore listeners + time tracker

**Sign-out:** `Auth.auth().signOut()` + `GIDSignIn.sharedInstance.signOut()` → state listener fires → `UserSession.stop()` → listeners removed → `AuthGate` shows `SignInView`

---

## 7. XP & Gamification System

### XP Awards

| Action | XP | Condition |
|--------|-----|-----------|
| View a card | +1 | First view only (`seenAt == nil`) |
| Save a card | +3 | On save only (not on unsave) |
| Open deep dive | +5 | First open only (`deepDiveOpenedAt == nil`) |
| Like a card | 0 | No XP (engagement signal only) |

### Rank Tiers

| Rank | XP Range | Next at |
|------|----------|---------|
| Reader | 0 – 99 | 100 |
| Student | 100 – 499 | 500 |
| Scholar | 500 – 1,999 | 2,000 |
| Polymath | 2,000+ | max |

**Progress bar:** `(totalXP - rank.minXP) / (nextRankXP - rank.minXP)`

### Streak Logic

1. On first card view each calendar day, compare `today` vs `lastReadDate`
2. Same day → no streak change
3. Yesterday → `currentStreak += 1`
4. Older (gap > 1 day) → `currentStreak = 1`
5. Always update `lastReadDate = today`
6. `longestStreak = max(longestStreak, currentStreak)`

---

## 8. Time Tracking

### Mechanism

- **30-second periodic flush** while app is foreground
- On `UIApplication.didBecomeActiveNotification` → start session + timer
- Every 30s → compute elapsed, write to Firestore, reset session start
- On `UIApplication.willResignActiveNotification` → stop timer, final flush
- **Maximum data loss on force-quit:** ~30 seconds

### Firestore Write Pattern

```swift
try await firestore.usageDoc(uid: uid).setData([
    "days.\(dateKey)": FieldValue.increment(Int64(elapsed)),
    "lastUpdatedAt": FieldValue.serverTimestamp(),
], merge: true)
```

Atomic per-day increment on a nested map field. Offline-safe via Firestore's local cache.

### Goals

- Daily default: 1,800 seconds (30 minutes)
- Weekly default: 12,600 seconds (3 hours 30 minutes)
- Stored in the same `/usage/main` document
- Auto-seeded on first launch if missing

---

## 9. Real-Time Data Flow

All stores use Firestore snapshot listeners for real-time updates:

```
Firestore document/collection change
    │
    ▼
Snapshot listener fires (local cache or network)
    │
    ▼
@Observable store property updates
    │
    ▼
SwiftUI view re-renders automatically
```

**Stores and their listeners:**

| Store | Listens to | Updates |
|-------|-----------|---------|
| `CardsStore` | `/cards` (ordered by `order`) | `cards: [Card]` |
| `CardStateStore` | `/users/{uid}/cardState/*` | `states: [String: CardState]` |
| `StatsStore` | `/users/{uid}/stats/main` | `stats: UserStats` |
| `ErudoTimeTracker` | `/users/{uid}/usage/main` | `todaySeconds`, `weekTotalSeconds`, goals |

### Write Path (example: saving a card)

```
User taps bookmark
    │
    ▼
ActionRow → session.xpService.toggleSave(cardId:)
    │
    ▼
XPService:
  1. Read current CardState from cardStateStore (local cache)
  2. Mutate: isSaved = true, savedAt = Date()
  3. Write to /users/{uid}/cardState/{cardId} (setData merge: true)
  4. Write XP increment to /users/{uid}/stats/main
    │
    ▼
Firestore listener fires (round-trip, near-instant with local cache)
    │
    ▼
CardStateStore.states updates → ActionRow re-renders (bookmark fills)
StatsStore.stats updates → ProfileView XP bar advances
```

---

## 10. Design System

### Colors

| Name | Hex | Usage |
|------|-----|-------|
| Paper | `#FAF7F2` | Background (warm off-white) |
| Ink | `#1F1A14` | Primary text (deep charcoal) |
| Ink Muted | `#7A7066` | Secondary text, labels |
| Ink Faint | `#BEB5A8` | Tertiary, dividers, disabled |
| Brand Red | `#FF3B30` | Accent: active saves/likes, progress bars, tab indicator |

### Typography

| Style | Font | Size | Weight |
|-------|------|------|--------|
| Headline | System serif (New York) | `.title` | Regular |
| Body | System serif | `.body` | Regular |
| Archetype tag | System sans | `.caption2` | Semibold, uppercase, tracking 2.4 |
| Sources | System serif | `.footnote` | Italic |
| Deep dive headline | System serif | `.largeTitle` | Regular |

### Haptics

| Trigger | Style |
|---------|-------|
| Save a card | Success |
| Like (double-tap) | Success |
| Open deep dive | Soft |
| Submit feedback | Success |
| Open feedback sheet | Soft |

---

## 11. Content Catalog

### Seed Data

- **Total cards:** 30 (order 0-29)
- **Cards with deep dives:** 6
- **Body budget:** ≤ 700 characters / ≤ 115 words / 2 paragraphs per card
- **Headline budget:** ≤ 65 characters

### Archetype Distribution

| Archetype | Count |
|-----------|-------|
| Counterintuitive | 4 |
| Hidden Assumption | 5 |
| Unexpected Connection | 5 |
| Historical Antecedent | 5 |
| Scale Shift | 6 |
| Mechanism Explainer | 5 |

### Topics Covered

Housing, zoning, transportation, climate, energy, infrastructure, economics, innovation, healthcare, labor, trade, transit, public health, fiscal policy, regulation, retail, rail, pharma, licensing, childcare.

---

## 12. File Inventory

### App/ (Core Services)

| File | Purpose |
|------|---------|
| `erudoApp.swift` | @main entry, Firebase init, environment setup |
| `AuthService.swift` | Google Sign-In + Firebase Auth |
| `UserSession.swift` | Per-user session aggregator |
| `FirestoreService.swift` | Singleton with all Firestore path references |
| `CardsStore.swift` | Card catalog listener |
| `CardStateStore.swift` | Per-card user state listener |
| `StatsStore.swift` | XP/streak stats listener |
| `XPService.swift` | XP awards, streak ticks, Firestore writes |
| `ErudoTimeTracker.swift` | Foreground time tracking with periodic flush |
| `RootView.swift` | Tab container (Feed + Profile) + TopIndicator |
| `Styling.swift` | Color palette, font definitions, view modifiers |
| `Haptics.swift` | UIImpactFeedbackGenerator wrappers |

### Models/

| File | Purpose |
|------|---------|
| `Card.swift` | Content model (Codable, @DocumentID) |
| `CardState.swift` | Per-card interaction state |
| `UserStats.swift` | XP/streak stats + Rank enum |
| `Archetype.swift` | Card category enum |
| `Feedback.swift` | Feedback category enum |

### Views/

| File | Purpose |
|------|---------|
| `AuthGate.swift` | Auth routing (SignIn vs RootView) |
| `SignInView.swift` | Google Sign-In screen |
| `FeedView.swift` | Vertical paged card scroll |
| `CardView.swift` | Single card layout + double-tap like |
| `ActionRow.swift` | Bottom action bar (5 icons) |
| `ProfileView.swift` | User dashboard |
| `SavedView.swift` | Saved cards list |
| `DeepDiveView.swift` | Extended article sheet |
| `FeedbackSheet.swift` | Feedback submission sheet |
| `ContributionGridView.swift` | 52-week activity heatmap |
| `ReadingTimeSection.swift` | Today/week reading time + goals |
| `FlyingHeart.swift` | Animated heart on double-tap |

---

## 13. Build & Distribution

- **Xcode:** 17+ (Swift 5, iOS 26.2 SDK)
- **Signing:** Automatic, paid Apple Developer Program
- **Distribution:** TestFlight (internal + external testing)
- **Bundle ID:** `com.vamsee.erudo`
- **Firebase project:** Configured via `GoogleService-Info.plist`
- **Firestore database:** Named `erudoapp` (not the default)

### Archive & Upload Flow

1. Destination: Any iOS Device (arm64)
2. Product → Archive
3. Organizer → Distribute App → App Store Connect → Upload
4. Wait 10-30 min for processing
5. App Store Connect → TestFlight → answer Export Compliance → add testers
