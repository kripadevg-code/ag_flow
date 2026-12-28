# AG Tasks

A task planner with sign-in, projects and due dates. Built with [AG Flow](../../README.md).

![AG Tasks on an Android phone](../../packages/ag_flow/doc/screenshots/tasks.webp)

## What to look at

- Sign-in guarded by `AgGuard`, and a session every page can read (`AgStateService`)
- Bottom-bar tabs in a go_router `ShellRoute`
- A paged list with a header that scrolls away: `AgLoadMore` and `AgListView(header: ...)`
- Ticking a task shows at once and rolls back if the write fails
- A Repo that falls back to saved tasks when the network is down
- A swapped network layer: [`DemoBackend`](lib/core/network/demo_backend.dart) is an `ApiProvider` that answers from memory, so the app runs without a server

## Backend

None: the backend is in the app, and your changes reset when it restarts.

## Run it

From this folder, create the platform folder you need, then run:

```bash
flutter create --platforms=android,ios .
flutter run
```

Any email and password signs you in.
