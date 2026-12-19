# Navigation and start-up

Getting to a screen, and getting the app open.

<a id="nav-follow-state"></a>
### DO let navigation follow state at sign-in, sign-out and onboarding.

Status: proposed · Checked by: `review`

A session can end in many ways: a tap, an expired token, a reply from the server. If each one pushes a route, one will be missed. Change the state once and let a single gate pick the screen.

**Good**

```dart
// Logout notifier
await ref.read(authRepositoryProvider).logout();
ref.invalidate(sessionStatusProvider); // the gate moves the user
```

**Bad**

```dart
await ref.read(authRepositoryProvider).logout();
context.goNamed(Routes.login.name);
```

**Exceptions:** Moving between ordinary pages. `context.pushNamed` is right there.

**See it in flutter_template:** [`RedirectGate`](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/lib/src/presentation/core/router/redirect_gate.dart)

<a id="nav-id-in-path"></a>
### DO put the id in the path.

Status: adopted · Checked by: `review`

A link, a notification or a restart can bring only a string. An object in `extra` is missing in all three cases, and the page crashes. With an id, the page can load what it needs.

**Good**

```dart
GoRoute(
  path: '/orders/:id',
  builder: (_, state) => OrderPage(id: state.pathParameters['id']!),
)
```

**Bad**

```dart
builder: (_, state) => OrderPage(order: state.extra as OrderModel)
```

<a id="nav-route-enum"></a>
### DO take every route path and name from the `Routes` enum.

Status: adopted · Checked by: `flutter_fast/hardcoded_route`

A route typed by hand fails only when someone taps it. An enum member fails when you compile.

**Good**

```dart
context.pushNamed(Routes.registration.name);
```

**Bad**

```dart
context.push('/registration');
```

**See it in flutter_template:** [the `Routes` enum](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/lib/src/presentation/core/router/routes.dart)

<a id="nav-start-without-network"></a>
### DON'T make the app wait on the network to start.

Status: proposed · Checked by: `review`

On a bad connection a waiting start looks like a broken app. Load what is on the device, show a screen, then ask the server.

**Good**

```dart
unawaited(pushService.subscribeToTopics());
runApp(const App());
```

**Bad**

```dart
await pushService.subscribeToTopics();
runApp(const App());
```
