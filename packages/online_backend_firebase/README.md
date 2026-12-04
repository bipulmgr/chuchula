# online_backend (Firebase)

The real online play backend. Its package name is the same as
`packages/online_backend` (the empty default), so the app picks one or the
other without code changes.

The default is the empty copy, which keeps the Firebase SDKs out of the
app and the download smaller. To build with online play, create
`pubspec_overrides.yaml` in the repository root:

```yaml
dependency_overrides:
  online_backend:
    path: packages/online_backend_firebase
```

then run `flutter pub get` and build with the Firebase settings in `.env`
(docs/FIREBASE_SETUP.md). Delete the file and run `flutter pub get` again
to go back. `pubspec_overrides.yaml` is git-ignored; `pubspec.lock` changes
while it is in place, so don't commit the lock file from such a build.
