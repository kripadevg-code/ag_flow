# Long Reads

A magazine with a front page, stories and comments. Built with [AG Flow](../../README.md).

![Long Reads on an Android phone](../../packages/ag_flow/doc/screenshots/blog.webp)

## What to look at

- Endless scrolling with `AgLoadMore` and `AgLimitOffsetPagination`
- A backend that wraps its lists (`{"posts": [...]}`), opened in the Service so no other layer knows
- Three levels of pages, each opening from a deep link: stories, story, comments
- Writing, editing and deleting a story

## Backend

[dummyjson.com](https://dummyjson.com) for the stories, which accepts writes but does not keep them, and [picsum.photos](https://picsum.photos) for the pictures.

## Run it

From this folder, create the platform folder you need, then run:

```bash
flutter create --platforms=android,ios .
flutter run
```

On Android, a release build needs the `INTERNET` permission in
`android/app/src/main/AndroidManifest.xml`; debug and profile builds have it.
