# Choreszo

[![CI](https://github.com/NieFajnyJan/Choreszo/actions/workflows/ci.yml/badge.svg)](https://github.com/NieFajnyJan/Choreszo/actions/workflows/ci.yml)

A chores app for families, for iPhone. Parents set up the household's chores, everyone sees what is theirs today on their own iPhone, and ticking something off syncs to the whole family and gets a little celebration. All data lives in iCloud (CloudKit), so there is no server to run and no accounts to create.

The app is meant for a small, invited group of families, not the App Store at large. That keeps scope down: no moderation, no analytics backend, no sign-up flow.

> **Status:** planning. The code is still the Xcode template. This README is the design doc until issues exist.

---

## Contents

- [Decisions so far](#decisions-so-far)
- [Goals and non-goals](#goals-and-non-goals)
- [Core concepts](#core-concepts)
- [Features](#features)
- [Celebrations](#celebrations)
- [How iCloud is used](#how-icloud-is-used)
- [Data model](#data-model)
- [App architecture](#app-architecture)
- [Localization](#localization)
- [Screens](#screens)
- [Roadmap](#roadmap)
- [Open questions](#open-questions)
- [Development setup](#development-setup)
- [Distribution](#distribution)

---

## Decisions so far

| Topic | Decision |
|---|---|
| Devices | **Every family member, kids included, has their own iPhone and Apple Account.** There are no managed profiles and no shared-device mode. |
| Motivation | **No points or rewards.** Instead, **congratulation screens** celebrate finished chores, finished days and streaks. |
| Languages | **English** (base language) and **Polish**. |
| Storage | iCloud / CloudKit only, with one shared zone per family. |
| Families | **Each person belongs to exactly one family.** No family switcher. |
| Approval | **Off by default.** Parents can turn it on per chore or for the whole family. |
| Kudos | **Everyone can send kudos**, kids included. |
| Bundle ID | `com.jan.Choreszo`, iCloud container `iCloud.com.jan.Choreszo`. |

---

## Goals and non-goals

**Goals**

- Each family member can see at a glance, on their own iPhone, what they have to do today.
- Recurring chores reschedule themselves, so parents set them up once.
- Finishing chores feels good: quick, satisfying feedback and celebrations.
- Changes reach everyone in the family within seconds, and the app works offline.
- No backend, no passwords: iCloud identity and CloudKit storage only.

**Non-goals**

- Points, rewards, allowance or real money.
- Profiles for people without their own device, or a shared-device mode.
- Android or web clients.
- Public sign-up or discovery between families.
- Belonging to more than one family at once.
- Leaderboards or ranking family members against each other.

---

## Core concepts

| Concept | Meaning |
|---|---|
| **Family** | A household. It owns all chores, members and history. One person (the *owner*, usually a parent) creates it and invites the others. |
| **Member** | A person in the family, with their own iPhone and Apple Account. Has a name, an avatar and colour, and a role. |
| **Role** | `parent` can create and edit chores, invite people and approve completions. `child` can see chores and mark them done. |
| **Chore** | Something that needs doing, e.g. "Empty the dishwasher". It can be one-off or recurring. |
| **Occurrence** | One instance of a recurring chore that is due on a given day. |
| **Completion** | A record that a member did an occurrence. If approval is on, a parent may need to approve it. |
| **Kudos** | A short "Well done!" any family member, kids included, sends to another member, shown as a celebration on their phone. |

---

## Features

### MVP (v0.1)

- **Create a family** and **invite members** through an iCloud share link (sent by Messages, AirDrop or anything else).
- **Chores**: title, optional notes, SF Symbol icon, room or area, assignee(s), due date.
- **Recurrence**: daily, specific weekdays, every N days or weeks, monthly.
- **Today view**: my chores today plus anything overdue.
- **Mark done** with one tap, and undo.
- **Basic celebration**: animation and haptic feedback on each completed chore, plus an "All done for today!" screen. See [Celebrations](#celebrations).
- **History**: who did what, and when.
- **English and Polish** from the first build.
- **Offline-first**: everything works without a connection and syncs later.

### Next (v0.2–v0.3)

- **Two recurrence modes**:
  - *Calendar-based*: "every Monday", whether or not last week's was done.
  - *Completion-based*: "3 days after it was last done", which suits things like watering plants or changing sheets.
- **Rotation**: a chore cycles through a list of members ("bins: Ania → Kuba → Tata → …").
- **"Anyone" chores**: unassigned; whoever does it first gets the credit.
- **Parent approval** (**off by default**; parents can turn it on per chore or for the whole family): a completion stays *pending* until a parent confirms it. A photo can optionally be attached as proof. Approval can trigger its own celebration ("Mum approved *Clean your room*!").
- **Streaks and kudos**: see [Celebrations](#celebrations).
- **Notifications**:
  - Local reminders at a chosen time ("You still have 2 chores today").
  - Family activity ("Kuba finished *Feed the cat*"), driven by CloudKit subscriptions.
  - Parent alerts for completions waiting for approval.
  - Kudos received.
- **Chore templates**: a starter pack of common chores, in both languages, to pick from when setting up a new family.

### Later / nice to have

- **Home Screen and Lock Screen widgets** (WidgetKit): "My chores today".
- **Siri and Shortcuts** (App Intents): "Mark *dishes* as done".
- **Vacation mode**: pause a member's chores and redistribute them.
- **Apple Watch** companion for ticking things off.

---

## Celebrations

Congratulation screens replace points and rewards as the main motivator. They should feel rewarding but never get in the way: a celebration can always be dismissed with a tap and never blocks the next action.

| Trigger | What happens | Size |
|---|---|---|
| A chore is marked done | Checkmark animation, haptic, short random message ("Nice!", "Super!") | Small, inline |
| All of my chores for today are done | Full-screen "All done for today!" with confetti and a summary of what I did | Large |
| A parent approves a completion | Banner with the parent's avatar: "Mum approved *Clean your room*" | Medium |
| Kudos received | Full-screen card with the sender's avatar and message | Large |
| Streak milestone (3, 7, 14, 30, 100 days) | Full-screen milestone badge | Large |
| The whole family finished today | Shared celebration shown to everyone: "The whole family finished today!" | Large |
| Weekly recap (e.g. Sunday evening) | A summary card: chores done this week, longest streak, most helpful moments | Large |

Design notes:

- **Many messages, picked at random**, written natively in both English and Polish, so it doesn't get repetitive.
- **Respect Reduce Motion**: fall back to a fade and a static illustration, with no confetti.
- **Show each celebration once**: remember locally which ones were already shown, so a big celebration doesn't repeat when the app reopens or data syncs again.
- **A streak** means consecutive days on which a member finished all of their chores. Days with nothing assigned don't break it.
- **Celebrate effort, don't compare.** Messages are about "you" and "the family", never "you beat your brother".

---

## How iCloud is used

### Why not plain SwiftData + CloudKit?

SwiftData's built-in CloudKit sync, and `NSPersistentCloudKitContainer` without extra work, syncs only the user's **private** database. That is fine for one person's devices, but a family needs data **shared between different Apple Accounts**. That requires **CloudKit sharing** (`CKShare`).

### Chosen approach: one shared zone per family

```
Owner's iCloud (private DB)                     Other members' iCloud (shared DB)
┌───────────────────────────────┐               ┌────────────────────────────┐
│ Zone: "Family-<uuid>"         │   CKShare     │ (same zone, visible via    │
│   Family record               │ ────────────▶ │  the shared database)      │
│   Member records              │  zone-wide    │                            │
│   Chore records               │  read/write   │                            │
│   Completion records          │               │                            │
│   Kudos records               │               │                            │
└───────────────────────────────┘               └────────────────────────────┘
```

- When a family is created, the app makes a **custom record zone** in the owner's private database and a **zone-wide `CKShare`** for it (iOS 15+).
- Invited members accept the share link on their own iPhone. From then on the zone appears in **their shared database**, with read/write permission.
- **Sync** uses **`CKSyncEngine`** (iOS 17+). It handles change tokens, push subscriptions, batching and retries, so we do not have to write that ourselves. One engine runs for the private database and one for the shared database.
- **Local cache**: a local-only **SwiftData** store (no CloudKit option turned on) that mirrors the records. The UI reads only from the local store, which is what makes the app work offline.
- **Users** do not need a separate account system. CloudKit tells us each participant's stable `userRecordID`. When someone joins, they claim their `Member` record (or create one), which links their iCloud user to it.
- **One family per person**: the app looks for exactly one family zone (owned in the private database or shared in via the shared database). If someone opens an invite while already in a family, the app tells them to leave the current family first.

**Alternative we considered:** Core Data with `NSPersistentCloudKitContainer` and its sharing APIs. It is less code to start with, but you have less control, it is harder to debug, and it ties the app to Core Data. `CKSyncEngine` with SwiftData is the more modern and transparent route. *(Re-check whether a newer iOS has added sharing to SwiftData before committing to this.)*

### Kids' Apple Accounts

Kids under 13 usually have **child accounts** managed through Apple's Family Sharing. These have iCloud and should be able to accept a CloudKit share, but this is a **risk to test early** (Phase 3). Things to check on a real child account:

- Accepting the share link works, including when Screen Time restrictions are on.
- Content & Privacy restrictions don't block the app or its iCloud access.
- Notifications arrive.

### Conflict strategy

CloudKit is last-writer-wins per record by default. The model is designed so that this rarely matters:

- **Completions, approvals and kudos are append-only records.** Two people ticking off different chores at once never touch the same record.
- **Nothing is stored as a counter.** Streaks, "all done today" and the "next due" date are **derived** from the completion log, not stored as a number two devices could overwrite.
- Edits to the same `Chore` at the same moment (rare, and parents only) keep the newest version. We can add a field-level merge later if it turns out to matter.

### Permissions: an honest note

A `CKShare` gives a participant read-only or read/write access to **the whole zone**. Kids need write access to mark chores done, so parent-only actions are **enforced by the app's UI, not by CloudKit**. That is fine for a family app. It is not a security boundary against a determined teenager with developer tools.

---

## Data model

The CloudKit record types are mirrored by SwiftData `@Model` classes. IDs are UUID strings used as `CKRecord.ID` record names, and references use `CKRecord.Reference` or plain ID strings.

```text
Family
  name: String
  createdAt: Date
  settings: weekStartsOn, requireApprovalByDefault (= false), timezone

Member
  displayName: String
  role: parent | child
  avatar: emoji or SF Symbol + color
  linkedUserRecordName: String?        // nil until the person accepts the invite and claims this member
  isActive: Bool

Chore
  title: String
  notes: String?
  icon: String                          // SF Symbol name
  area: String?                         // "Kitchen", "Garden", ...
  assignment: fixed([memberID]) | rotating([memberID], startIndex) | anyone
  schedule: once(date) | calendar(rule) | afterCompletion(interval)
  startDate: Date
  requiresApproval: Bool?               // nil = use the family default
  isArchived: Bool
  createdBy: memberID

Completion                              // append-only
  choreID
  occurrenceDate: Date                  // which occurrence this completes
  memberID                              // who did it
  completedAt: Date
  status: done | pending | approved | rejected
  reviewedBy: memberID?
  photo: CKAsset?

Kudos                                   // append-only
  fromMemberID, toMemberID
  message: String?                      // free text, or nil = a random built-in message
  relatedChoreID: String?
  sentAt: Date
```

Celebration "already shown" state is **local-only** (per device), not synced.

**Recurrence rules** are stored as a small Codable struct (frequency, interval, weekdays, day of month). That struct is turned into occurrences by a pure, well-tested `Scheduler` that has no CloudKit or UI dependencies.

---

## App architecture

- **SwiftUI** with the **Observation** framework (`@Observable`).
- **Swift 6** language mode, so complete strict-concurrency checking is always on. The separate *Strict Concurrency Checking* build setting only applies to Swift 5 and is left unset.
- **Default actor isolation: `MainActor`.** Code runs on the main actor unless it says otherwise, which suits a SwiftUI app and avoids a lot of `@MainActor` boilerplate. Pure logic in `Domain/` and background sync work in `Sync/` opt out explicitly (`nonisolated`, or their own actors). *Approachable Concurrency* is also on, the Xcode 26 default.
- **Deployment target:** iOS 26.

```
Choreszo/
├── App/                 ChoreszoApp, root navigation, dependency setup
├── Models/              Domain types + SwiftData @Model classes
├── Domain/              Scheduler (recurrence), Rotation, Streaks — pure logic
├── Sync/                CKSyncEngine delegates, record <-> model mapping, share management
├── Features/
│   ├── Onboarding/      Create family / accept invite / claim "who am I"
│   ├── Today/
│   ├── Chores/          List, detail, editor
│   ├── Celebrations/    Celebration engine (what to show, when) + views
│   ├── Family/          Members, invites, roles, kudos
│   ├── History/
│   └── Settings/
├── Notifications/       Local reminders, push handling
└── Resources/           Assets, String Catalog (Localizable.xcstrings)
ChoreszoTests/           Swift Testing: Scheduler, Rotation, Streaks, celebration triggers, mapping
ChoreszoUITests/
```

Principles:

- **The UI never talks to CloudKit directly.** Views read the local store and write to it through a repository. The sync layer pushes and pulls in the background.
- **Domain logic is pure** (dates in, occurrences out) so it can be unit tested without iCloud. Recurrence, streaks and time zones are where most of the bugs will be.
- **The celebration engine is pure too**: given the completion log and "already shown" state, it decides which celebration (if any) to show. That makes it easy to test.

---

## Localization

- **English** is the base language; **Polish** is a full translation, kept in sync from the first build.
- Use a **String Catalog** (`Localizable.xcstrings`). Every user-facing string goes through it, with no hard-coded text in views.
- **Polish plurals** have more forms than English (1 *obowiązek*, 2 *obowiązki*, 5 *obowiązków*). Use the String Catalog's plural variants for every count, not string concatenation.
- **Dates and weekdays** come from `Date.FormatStyle` with the user's locale, never hand-written formats. The week starts on Monday in Poland, so the family setting "week starts on" defaults to the locale's value.
- **Celebration messages and chore templates** are written separately in each language, not translated word for word, so they sound natural.
- **Chore titles that users type** are not translated. They stay as the parent wrote them.
- Test with the **Polish scheme language** and with a pseudo-language for long strings, because Polish text is often longer than English and breaks tight layouts.

---

## Screens

1. **Onboarding**
   - "Create a family" (name it, add yourself as parent, invite the others), or
   - "Join a family" (open an invite link), then
   - "Who are you?" (claim your `Member`, or create one if the parent didn't add you yet).
2. **Today**: my chores due today plus overdue ones, a big tap-to-complete target, and a progress ring that leads to the "All done!" celebration.
3. **Chores**: all chores, filterable by person, area or "unassigned". Parents get add and edit.
4. **Chore editor**: title, icon, area, assignees or rotation, schedule, approval toggle.
5. **Family**: member list with today's progress, invite link (share sheet with `UICloudSharingController`), roles, and a "Send kudos" button on every member (available to everyone).
6. **Approvals** (parents only): completions waiting for review.
7. **Celebrations**: full-screen overlays (see [Celebrations](#celebrations)), plus a small "My achievements" page listing reached streak milestones.
8. **History**: a timeline of completions and kudos, filterable.
9. **Settings**: notifications, week start, approval default, leave family, iCloud status. Language follows the iOS per-app language setting.

**Edge states to design for:** not signed in to iCloud, iCloud storage full, offline, an invite that was revoked, a child account blocked by Screen Time, and the owner leaving or deleting the family (for other members this deletes the shared zone).

---

## Roadmap

Each phase should become a milestone with its own issues.

| Phase | Outcome |
|---|---|
| **0. Foundations** | Project structure, Swift 6, CloudKit container and capabilities, CI build, Swift Testing set up, String Catalog with English and Polish. |
| **1. Local-only MVP** | SwiftData models, Scheduler with tests, Today, Chores, editor, History and the basic celebration, all working on one device without sync. |
| **2. iCloud sync (private)** | `CKSyncEngine` syncing the owner's family zone across their own devices. |
| **3. Family sharing** | Zone-wide `CKShare`, invite and accept flow, shared-database engine, member claiming. **Test with a real child account here.** |
| **4. Roles and approvals** | Parent and child UI gating, pending, approved and rejected completions, photo proof. |
| **5. Notifications** | Local reminders, activity pushes from CloudKit subscriptions. |
| **6. Celebrations and streaks** | Full celebration engine: streaks, milestones, kudos, family-wide and weekly celebrations. |
| **7. Polish and release** | Widgets, App Intents, accessibility pass, app icon, privacy policy, TestFlight for parents, then an unlisted App Store release so kids can install it. |

Building local-first before adding sync (phases 1 → 2 → 3) keeps the hard CloudKit work separate from product iteration.

---

## Open questions

None right now. All earlier questions are answered in [Decisions so far](#decisions-so-far).

---

## Development setup

### Requirements

- Xcode 26.x, iOS 26 SDK
- A **paid Apple Developer Program membership**. CloudKit and push notifications are not available with a free account.
- A real device, or a simulator signed in to iCloud. Testing sharing needs **two different Apple Accounts**, and ideally a real **child account** as well.

### One-time project configuration

> ⚠️ The bundle ID is **`com.jan.Choreszo`** and the container is **`iCloud.com.jan.Choreszo`**. CloudKit containers **can never be deleted or renamed**, so don't change either name once the container has been created.

1. **Signing & Capabilities**: pick your paid team, then **+ iCloud**: tick **CloudKit** and add the container `iCloud.com.jan.Choreszo`.
2. **+ Push Notifications**.
3. **+ Background Modes**: tick **Remote notifications**.
4. In `Info.plist`, add `CKSharingSupported = YES` so the app can accept share links.
5. **Project → Info → Localizations**: add **Polish**.
6. Open the [CloudKit Console](https://icloud.developer.apple.com/) to inspect records in the **Development** environment.

### CloudKit schema rules

- In Development, record types are created automatically the first time they are saved.
- Before any TestFlight build, **deploy the schema to Production** in the CloudKit Console.
- In Production, **fields and record types can be added but never removed or renamed**. Plan field names carefully, and prefer adding new fields over changing old ones.

### Running

Open `Choreszo/Choreszo.xcodeproj`, select the `Choreszo` scheme and run. Tests run with ⌘U. To check Polish, edit the scheme and set **App Language** to Polish.

### Continuous integration

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) builds the app and runs the tests on every push to `main` and every pull request, on GitHub's `macos-26` runner with **Xcode 26.5** and an **iPhone 17 Pro (iOS 26.5)** simulator. Warnings are treated as errors there, so a warning fails the build. If tests fail, the `.xcresult` bundle is attached to the run for download.

When you upgrade Xcode locally, update `DEVELOPER_DIR` and the simulator `OS` in the workflow to match, using what the [runner image](https://github.com/actions/runner-images/blob/main/images/macos/macos-26-arm64-Readme.md) offers.

---

## Distribution

### What is TestFlight?

**TestFlight** is Apple's official way to hand out beta versions of an iOS app before (or instead of) a normal App Store release. The developer uploads a build to App Store Connect and invites testers by email or with a public link. Testers install Apple's free **TestFlight** app and install the beta from there. Builds expire after **90 days**, so a new one has to be uploaded regularly. Builds for testers outside your own developer team need a short Beta App Review first.

**Limitation that matters here:** the [TestFlight terms](https://apple.com/legal/internet-services/testflight) say **children under 13** (or the local minimum age, which can be higher in some countries) **can't use TestFlight**. Young kids therefore can't install the app through TestFlight.

### Options

| Option | Who can install | Notes |
|---|---|---|
| **TestFlight** | Parents and teens (13+) | Easy, good for early testing. Builds expire after 90 days. Not for younger kids. |
| **Unlisted App Store app** | Everyone, including child accounts | Full App Review, but the app is hidden from search and only reachable by a direct link. Needs a privacy policy and an age rating. A parent may need to approve the download through Ask to Buy. |
| **Ad hoc** | Specific registered iPhones (up to 100 per year) | Works for kids, but you must collect each phone's device ID and install builds by hand. Clumsy, but a possible stopgap. |

**Plan:** use TestFlight with parents (and older kids) during development. Before younger kids join, release as an **unlisted App Store app**.

---

## License

See [LICENSE](LICENSE).
