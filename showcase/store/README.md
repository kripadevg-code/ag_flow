# Daily Goods

A shop with categories, product pages and a bag. Built with [AG Flow](../../README.md).

![Daily Goods on an Android phone](../../packages/ag_flow/doc/screenshots/store.webp)

## What to look at

- A category filter kept in the Controller and loaded with `loadInitial()`
- A page body of your own: `buildSuccess` returns a plain `GridView`, and loading, error and empty states still work
- One bag shared by every page: [`BagService`](lib/core/bag/bag_service.dart) is an `AgStateService`
- `AgRetryPolicy`: failed requests are retried before the user sees an error
- Add, edit and delete with the same method names on every layer

## Backend

[fakestoreapi.com](https://fakestoreapi.com). It accepts writes but does not keep them.

## Run it

From this folder, create the platform folder you need, then run:

```bash
flutter create --platforms=android,ios .
flutter run
```

On Android, a release build needs the `INTERNET` permission in
`android/app/src/main/AndroidManifest.xml`; debug and profile builds have it.
