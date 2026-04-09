# FlowQ

I built FlowQ because I genuinely kept forgetting to drink water while coding. I tried a few apps on the store, but they were all bloated with ads or wanted me to create an account just to log a glass of water. That felt like overkill, so I decided to make my own.

FlowQ is a simple, offline-first hydration tracker. It does exactly what it says on the tin: you set a daily goal, log your water intake, and it helps you keep a streak going. 

Under the hood, it's just Flutter. I used Hive for local storage since I wanted everything to stay on the device—no cloud sync or weird tracking involved. For the charts in the analytics tab, I went with `fl_chart`. Setting up `flutter_local_notifications` for the reminders was honestly a bit of a headache with the background permissions, but it runs pretty smoothly now and you can customize when you want to be pinged.

### Running it yourself

If you want to spin this up locally, just make sure you have the Flutter SDK installed.

Clone the repo, install the packages, and run it:

```bash
flutter pub get
flutter run
```

It should build fine for both iOS and Android. I haven't done much testing on web or desktop since I mostly use it on my phone, but in theory, it should work.

### What's next

Right now it handles the basics, but I might add some custom drink types (like coffee or tea) later on if I find the time. Feel free to open an issue or a PR if you spot any bugs—or just want to add something cool. I'm usually pretty quick to respond.
