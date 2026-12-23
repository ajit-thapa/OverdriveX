# Overdrive car app

The Android app that runs on the car's own screen. This is a shell: it opens,
shows the screen's model and system build, and has the contract's message types
in `contract/`. It does not record, read the car or accept phones yet.

```
./gradlew :contract:test :app:assembleDebug
```
