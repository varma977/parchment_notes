    # Taskee — Feature & Development Summary

## Table of Contents
- [Architecture Fixes](#architecture-fixes)
- [UI Enhancements](#ui-enhancements)
- [App Shortcuts](#app-shortcuts)
- [Home Screen Widget](#home-screen-widget-android)
- [Dynamic App Icons](#dynamic-app-icons)
- [Native Setup Required](#native-setup-required)
- [File Map](#file-map)

---

## Architecture Fixes

### Layer Violation Fixed
`HomeScreen` was directly calling `NotificationService` (data layer) from the View. Fixed by creating `PermissionCubit` in the shared presentation layer.

```
Before: HomeScreen → NotificationService (data layer) ❌
After:  HomeScreen → PermissionCubit → NotificationService ✅
```

**Files:**
- `lib/features/shared/cubit/permission_cubit.dart` — new cubit wrapping permission checks
- `lib/di/dependency_injection.dart` — registered `PermissionCubit`
- `lib/main.dart` — provided `PermissionCubit` in `MultiBlocProvider`

### Typo Fix
`features/todo/data/repositorie/` renamed to `features/todo/data/repositories/`

### Centralized Category Utils
Removed duplicated `_getCategoryColor()` from multiple widgets. Single source of truth now at `lib/app/helper/category_utils.dart`.

---

## UI Enhancements

### Dynamic Category Icons
Every category now has a dedicated icon shown on chips, task cards, and note cards.

| Category | Icon |
|----------|------|
| Work | `work_outline_rounded` |
| Personal | `person_outline_rounded` |
| Shopping | `shopping_cart_outlined` |
| Ideas | `lightbulb_outline_rounded` |
| All | `grid_view_rounded` |
| Others | `folder_outlined` |

Icons appear on:
- Home screen category filter chips
- Create/edit task category selector chips
- Task list item category badge
- Note card category badge

### Overdue Task Highlighting
Tasks past their due date (not completed) show:
- Red border on the card
- Red right-side accent bar instead of category color
- `"Overdue · 3:00 PM"` label in red bold text

### Smart Due Date Labels
| Condition | Label shown |
|-----------|-------------|
| Past due (incomplete) | `Overdue · 3:00 PM` |
| Due today (incomplete) | `Today · 3:00 PM` |
| Due tomorrow (incomplete) | `Tomorrow · 3:00 PM` |
| Any other date | `Jun 15 · 3:00 PM` |
| Completed task | Full date · time (struck through) |

### Task Stats Bar
Shown above the task list whenever tasks exist. Displays:
- Pending count (orange)
- Done count (green)
- Progress fill pill (proportion of tasks completed)

### Undo Delete Snackbar
Deleting a task via swipe shows a snackbar with an **Undo** button that restores the task. Previously coded but commented out — now enabled.

---

## App Shortcuts

Long-press the Taskee app icon to see quick action shortcuts.

| Shortcut | Action |
|----------|--------|
| **New Task** | Opens create screen on Task tab |
| **New Note** | Opens create screen on Note tab |

**How it works:**
- Uses `quick_actions` Flutter package
- Shortcuts initialized in `MyApp.initState()`
- `HomeScreen` listens via `pendingShortcutAction` (global `ValueNotifier`)
- Navigation triggered via `context.gotTo(CreateTaskOrNoteScreen())`

**Files:**
- `lib/main.dart` — `_initQuickActions()`, `pendingShortcutAction` notifier
- `lib/features/todo/presentation/pages/home/home_screen.dart` — `_handleShortcut()`

---

## Home Screen Widget (Android)

A widget you can add to your Android home screen showing task stats and recent tasks.

### Widget Contents
- App name + last updated time
- **Pending** task count (orange)
- **Done** task count (green)
- Up to 3 recent pending task titles

### How to Add the Widget
1. Long-press your Android home screen
2. Tap **Widgets**
3. Find **Taskee** and drag it to your home screen
4. Widget auto-updates every 30 minutes or whenever tasks change in the app

### How Data Updates
Every time `TodoBloc` emits `TodoLoadedState`, `WidgetService.updateWidget()` is called automatically via `BlocListener` in `MyApp`. No manual refresh needed.

### Files
| File | Purpose |
|------|---------|
| `lib/features/todo/data/datasource/widget_service.dart` | Dart service — pushes data to widget |
| `android/.../TaskeeWidgetProvider.kt` | Android `AppWidgetProvider` — renders RemoteViews |
| `android/.../res/layout/task_widget.xml` | Widget layout XML |
| `android/.../res/xml/task_widget_info.xml` | Widget metadata (size, refresh interval) |
| `android/.../res/drawable/widget_background.xml` | Parchment rounded card background |
| `android/.../res/values/strings.xml` | App name string resource |
| `android/.../AndroidManifest.xml` | Registers `TaskeeWidgetProvider` receiver |

---

## Dynamic App Icons

Switch the app launcher icon from inside the app settings.

### How to Access
Tap the **tune (⊞) icon** in the top-right of the home screen → Settings sheet opens → select an icon variant.

### Icon Variants
| Variant | Description |
|---------|-------------|
| **Default** | Original Taskee icon |
| **Dark** | Dark background variant |
| **Vibrant** | Green/vibrant variant |

### Platform Support
- **iOS** — fully supported via native alternate icons API (`CFBundleAlternateIcons`)
- **Android** — supported via activity-alias switching

### Files
| File | Purpose |
|------|---------|
| `lib/features/shared/widgets/app_icon_switcher.dart` | Settings sheet UI + icon switching logic |
| `ios/Runner/Info.plist` | `CFBundleAlternateIcons` entries for `AppIcon-Dark` and `AppIcon-Vibrant` |
| `android/.../AndroidManifest.xml` | `activity-alias` entries for each icon variant |

---

## Native Setup Required

Some features need image assets or Xcode configuration you must add manually.

### 1. Android Alternate Icons (Dynamic Icons)
The manifest has aliases ready. You need to add the actual icon image files:

Place images in all mipmap density folders:
```
android/app/src/main/res/
├── mipmap-hdpi/
│   ├── ic_launcher_dark.png     (72×72 px)
│   └── ic_launcher_vibrant.png  (72×72 px)
├── mipmap-mdpi/
│   ├── ic_launcher_dark.png     (48×48 px)
│   └── ic_launcher_vibrant.png  (48×48 px)
├── mipmap-xhdpi/
│   ├── ic_launcher_dark.png     (96×96 px)
│   └── ic_launcher_vibrant.png  (96×96 px)
├── mipmap-xxhdpi/
│   ├── ic_launcher_dark.png     (144×144 px)
│   └── ic_launcher_vibrant.png  (144×144 px)
└── mipmap-xxxhdpi/
    ├── ic_launcher_dark.png     (192×192 px)
    └── ic_launcher_vibrant.png  (192×192 px)
```

Then in `AndroidManifest.xml`, update the dark/vibrant aliases:
```xml
<!-- change these two aliases from ic_launcher to the actual drawables -->
android:icon="@mipmap/ic_launcher_dark"
android:icon="@mipmap/ic_launcher_vibrant"
```

### 2. iOS Alternate Icons (Dynamic Icons)
Add icon image sets in Xcode:
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select `Assets.xcassets`
3. Add new **Image Set** named `AppIcon-Dark`
4. Add new **Image Set** named `AppIcon-Vibrant`
5. Add icon PNGs at sizes: `60×60`, `120×120`, `180×180` (for iPhone)

The `Info.plist` already has the `CFBundleAlternateIcons` entries pointing to these names.

### 3. iOS Home Screen Widget (WidgetKit)
The Dart `WidgetService` is ready. The iOS native side requires a **Widget Extension** in Xcode:

1. In Xcode: **File → New → Target → Widget Extension**
2. Name it `TaskeeWidget`
3. Enable **App Groups**: `group.com.localhostsoftwares.notes` in both Runner and the extension
4. In the extension's Swift file, read data using:
```swift
import WidgetKit
import SwiftUI

struct TaskeeEntry: TimelineEntry {
    let date: Date
    let pendingCount: Int
    let doneCount: Int
    let recentTasks: [String]
}

struct Provider: TimelineProvider {
    func getSnapshot(in context: Context, completion: @escaping (TaskeeEntry) -> Void) {
        let userDefaults = UserDefaults(suiteName: "group.com.localhostsoftwares.notes")
        let pending = userDefaults?.integer(forKey: "pending_count") ?? 0
        let done = userDefaults?.integer(forKey: "done_count") ?? 0
        let tasksJson = userDefaults?.string(forKey: "recent_tasks") ?? "[]"
        // parse tasksJson and pass to entry
        completion(TaskeeEntry(date: Date(), pendingCount: pending, doneCount: done, recentTasks: []))
    }
    // implement placeholder() and getTimeline() similarly
}
```

---

## File Map

```
lib/
├── app/
│   └── helper/
│       └── category_utils.dart          ← icons + colors per category
├── di/
│   └── dependency_injection.dart        ← PermissionCubit registered
├── features/
│   ├── shared/
│   │   ├── cubit/
│   │   │   └── permission_cubit.dart    ← notification permission state
│   │   └── widgets/
│   │       └── app_icon_switcher.dart   ← settings sheet + icon switcher UI
│   └── todo/
│       ├── data/
│       │   ├── datasource/
│       │   │   └── widget_service.dart  ← home widget data updater
│       │   └── repositories/           ← (was: repositorie — typo fixed)
│       └── presentation/
│           └── pages/home/widget/
│               ├── todo_list_item.dart  ← overdue highlight, category icon, smart labels
│               └── task_widget.dart     ← stats bar, undo delete
└── main.dart                            ← QuickActions, WidgetService init, BlocListener

android/app/src/main/
├── kotlin/com/example/taskee/
│   └── TaskeeWidgetProvider.kt          ← Android widget provider
├── res/
│   ├── drawable/
│   │   ├── widget_background.xml
│   │   ├── stat_bg_pending.xml
│   │   └── stat_bg_done.xml
│   ├── layout/
│   │   └── task_widget.xml              ← widget layout
│   ├── values/
│   │   └── strings.xml
│   └── xml/
│       └── task_widget_info.xml         ← widget metadata
└── AndroidManifest.xml                  ← widget receiver + activity-aliases

ios/Runner/
└── Info.plist                           ← CFBundleAlternateIcons config
```

---

## Packages Added

| Package | Version | Purpose |
|---------|---------|---------|
| `quick_actions` | `^1.1.0` | Long-press app icon shortcuts |
| `home_widget` | `^0.7.0` | Home screen widget data bridge |
| `flutter_dynamic_icon` | `^2.1.0` | Alternate app icon switching |