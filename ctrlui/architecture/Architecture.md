# CtrlUi — Physical Architecture

- Decision: APPROVED
- Approval date: 2026-12-27
- Architecture: Stable Core – Replaceable Providers/Adapters – Independent Orchestration
- Scope: local-first, offline, Android native.
- This document records the approved directory/responsibility tree.
- Directory groups are not automatically one-to-one with Gradle modules.
  The exact Gradle module graph is a separate design decision.

## 1. Approved directory tree

```text
ctrlui/
├── app/
│   └── src/main/
│       ├── kotlin/.../app/
│       │   ├── CtrlUiApp.kt
│       │   ├── AppGraph.kt
│       │   ├── navigation/
│       │   └── lifecycle/
│       └── AndroidManifest.xml
│
├── core/
│   ├── common/
│   ├── model/
│   ├── domain/
│   ├── contracts/
│   └── application/
│
├── orchestration/
│   └── src/main/kotlin/.../
│       ├── registry/
│       ├── capability/
│       ├── resolver/
│       ├── planner/
│       └── fallback/
│
├── data/
│   └── local/
│       └── src/main/kotlin/.../
│           ├── database/
│           ├── dao/
│           ├── entity/
│           ├── mapper/
│           ├── repository/
│           ├── datastore/
│           ├── migration/
│           └── backup/
│
├── providers/
│   ├── analysis/
│   │   ├── dump/
│   │   ├── vision/
│   │   └── hybrid/
│   ├── execution/
│   │   ├── accessibility/
│   │   ├── adb/
│   │   └── shizuku/
│   └── storage/
│       └── local/
│
├── platform/
│   ├── android/
│   ├── accessibility/
│   ├── overlay/
│   ├── media-projection/
│   ├── permission/
│   └── termux/
│
├── features/
│   ├── build/
│   ├── flow/
│   ├── template/
│   ├── simulator/
│   └── live/
│
├── designsystem/
│   ├── theme/
│   ├── components/
│   └── icons/
│
├── testing/
│   ├── fixtures/
│   ├── test-data/
│   └── contract-tests/
│
├── build-logic/
├── gradle/
├── build.gradle.kts
├── settings.gradle.kts
└── gradle.properties
```

## 2. Approved technical baseline

The following versions are the compatibility-tested baseline.
Do not silently replace them with newer or stable alternatives.

| Component | Selected version |
|---|---|
| Android Gradle Plugin | 9.6.0-rc01 |
| Gradle | 9.9.4 |
| Kotlin | 2.5.0 — AGP built-in Kotlin |
| JDK | 21 |
| Java/Kotlin bytecode | 17 |
| KSP | 2.3.16 |
| Compose BOM | 2026.12.00 |
| Room3 | 3.0.3 |
| compileSdk | 37 |
| compileSdkMinor | 1 |
| minSdk | 26 |
| targetSdk | 37 |
| Build Tools | 37.0.0 |

Compatibility evidence:
- Isolated Debug build succeeded.
- Isolated Release APK and AAB builds succeeded.
- Fresh explicit R8 task succeeded.
- Room3/KSP dependencies were part of the tested project.
- The targeted ACCESS_NETWORK_STATE permission was absent after removing unused WorkManager.
- The permission check was targeted, not a complete permission inventory.
- No on-device runtime smoke test has been recorded.

This baseline is approved for architecture and subsequent implementation planning.
It is not a claim that every application feature has already passed runtime testing.

## 3. Dependency rules

1. Core owns canonical models, business rules, use cases, capability contracts,
   provider contracts and normalized error contracts.
2. Core must not depend on Android SDK, Termux, ADB, Accessibility,
   concrete providers or networking.
3. Features invoke application/use-case contracts, not concrete providers.
4. Providers implement Core contracts and remain replaceable.
5. Orchestration owns provider registration, capability resolution,
   planning and explicit fallback policy.
6. Data owns persistence, repository implementations, migration,
   import/export and recovery.
7. Platform isolates Android-specific APIs and permissions.
8. App is the composition root that assembles approved implementations.
9. Simulator must remain offline and must not invoke device execution adapters.
10. Provider code must not override business rules or report false success.

## 4. Data invariants

Canonical models to design before implementation:
- Screen
- Node
- Flow
- Transition
- Action
- Template
- Simulation Result

Node must preserve bounds, properties, provenance and confidence where available.
Dump and Vision observations of the same component must merge into one canonical
Node while retaining source provenance. Different components must not be merged
merely because they are nearby or visually similar.

Flow Previous edits an existing screen and must not create a duplicate screen
or transition. Re-analysis preserves earlier history and does not create a new
Flow screen by itself.

Schema must be versioned. Storage/provider replacement must not silently corrupt
persisted data.

## 5. Local-first and security boundaries

- No Remote Engine, Cloud, Sync or Networking dependency in this phase.
- Termux is optional; Core and the application must not require it.
- WorkManager is excluded by default because the compatibility test found
  no source API usage and it introduced an unnecessary permission.
- No broad Android permissions by default.
- Accessibility, Overlay, MediaProjection, ADB and Shizuku are enabled only
  for explicitly designed features and their required permissions.
- No arbitrary downloaded plugin code or dynamic code execution.

## 6. Next architecture decisions

Before creating the source scaffold:
1. Define the exact Gradle module graph and allowed dependency edges.
2. Define package naming and public/internal API boundaries.
3. Define canonical data models and stable identifiers.
4. Define provider contracts, lifecycle, cancellation and error taxonomy.
5. Define orchestration and capability-resolution state transitions.
6. Define Room3 schema, repository boundaries and migration strategy.
7. Define test layers and provider contract/regression requirements.

Only after these decisions are documented should the physical source scaffold
and Gradle configuration be created.
