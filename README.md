# rescript-teelm

ReScript bindings for [`teelm`](https://www.npmjs.com/package/teelm).

`teelm` is a small Elm Architecture-style UI library for JavaScript.
`rescript-teelm` lets you use it from ReScript with typed commands, effects, subscriptions, decoders, and JSX.

## Status

Experimental bindings.

The API is still being shaped, especially around JSX DOM props, effects, subscriptions, and decoder interop.

## Installation

```sh
npm install rescript-teelm teelm
```

or with Bun:

```sh
bun add rescript-teelm teelm
```

## ReScript configuration

Add `rescript-teelm` to `bs-dependencies` in your `rescript.json`:

```json
{
  "bs-dependencies": ["rescript-teelm"]
}
```

To use JSX, configure ReScript JSX v4 to use `TeelmJsx`:

```json
{
  "jsx": {
    "version": 4,
    "module": "TeelmJsx"
  }
}
```

A minimal full config may look like this:

```json
{
  "name": "my-teelm-app",
  "sources": [
    {
      "dir": "src",
      "subdirs": true
    }
  ],
  "package-specs": {
    "module": "esmodule",
    "in-source": true
  },
  "suffix": ".res.js",
  "bs-dependencies": ["rescript-teelm"],
  "jsx": {
    "version": 4,
    "module": "TeelmJsx"
  }
}
```

## Basic usage

```rescript
open Teelm

type state = {
  count: int,
}

type msg =
  | Inc
  | Dec

let init = noFx({count: 0})

let update = (state, msg) =>
  switch msg {
  | Inc => {...state, count: state.count + 1}->noFx
  | Dec => {...state, count: state.count - 1}->noFx
  }

let view = (state, dispatch) =>
  <div className="counter">
    <h1>{text("Counter")}</h1>

    <button onClick={_ => dispatch(Dec)}>
      {text("-")}
    </button>

    <span>
      {TeelmJsx.int(state.count)}
    </span>

    <button onClick={_ => dispatch(Inc)}>
      {text("+")}
    </button>
  </div>

let start = node =>
  App.make({
    init,
    update,
    view,
    node,
    debug: true,
  })
```

## JSX notes

String, int, and float children must be converted to Teelm JSX elements.

Use:

```rescript
{text("Hello")}
{TeelmJsx.int(123)}
{TeelmJsx.float(1.5)}
```

Do not use raw expression children like this:

```rescript
{"Hello"}
{123}
{1.5}
```

Those are plain ReScript values, while JSX children must be `TeelmJsx.element`.

## Effects

Effects are returned from `update` with `withFx`.

```rescript
type msg =
  | Inc
  | DelayedInc

let update = (state, msg) =>
  switch msg {
  | Inc =>
    {...state, count: state.count + 1}->noFx

  | DelayedInc =>
    state->withFx([
      Teelm_Fx.delay(500, Inc),
      Teelm_Fx.log("Scheduled delayed increment"),
    ])
  }
```

Available effect helpers include:

```rescript
Teelm_Fx.delay
Teelm_Fx.navigate
Teelm_Fx.log
Teelm_Fx.dispatchMsg
Teelm_Fx.storageSet
Teelm_Fx.http
```

## Subscriptions

Subscriptions are returned as an array of optional subscriptions.

```rescript
let subscriptions = state => [
  state.auto ? Some(Teelm_Subs.interval(1000, Inc)) : None,
  Some(Teelm_Subs.onKeyDown((key, _event) => KeyDown(key))),
]
```

Available subscription helpers include:

```rescript
Teelm_Subs.interval
Teelm_Subs.intervalWithNow
Teelm_Subs.onKeyDown
Teelm_Subs.onKeyUp
Teelm_Subs.onMouseMove
Teelm_Subs.onResize
Teelm_Subs.onUrlChange
Teelm_Subs.onAnimationFrame
Teelm_Subs.onEvent
Teelm_Subs.WebSocket.make
```

You can also build custom subscriptions with `Teelm_Subs.make`.

## Decoders

`rescript-teelm` exposes decoders using native ReScript `result`.

That means you can use:

```rescript
Ok(value)
Error(message)
```

instead of Teelm’s internal JavaScript shape.

Example:

```rescript
type user = {
  name: string,
}

let userDecoder: Teelm_Decode.decoder<user> =
  Teelm_Decode.field("name", Teelm_Decode.string)
  ->Teelm_Decode.map(name => {name})

let result =
  Teelm_Decode.fromJsonString(userDecoder, "{\"name\":\"Teelm\"}")

switch result {
| Ok(user) => Js.Console.log(user.name)
| Error(message) => Js.Console.error(message)
}
```

Internally, the wrapper converts native ReScript `result<'ok, 'err>` to the Teelm runtime shape:

```js
{ tag: "Ok", value: ... }
{ tag: "Err", error: ... }
```

## HTTP

HTTP effects also use native ReScript `result`.

```rescript
type user = {
  name: string,
}

type msg =
  | UserLoaded(user)
  | UserFailed(Teelm_Fx_Types.httpError)

let userDecoder =
  Teelm_Decode.field("name", Teelm_Decode.string)
  ->Teelm_Decode.map(name => {name})

let loadUser =
  Teelm_Fx.http({
    url: "/api/user",
    decoder: userDecoder,
    toMsg: result =>
      switch result {
      | Ok(user) => UserLoaded(user)
      | Error(error) => UserFailed(error)
      },
    expect: #json,
    timeoutMs: 5000,
  })
```

## App lifecycle hooks

`App.make` supports lifecycle hooks:

```rescript
let start = node =>
  App.make({
    init,
    update,
    view,
    subscriptions,
    node,
    debug: true,
    onMount: ctx => {
      Js.Console.log("mounted")
    },
    afterRender: ctx => {
      ()
    },
    onUnmount: ctx => {
      Js.Console.log("unmounted")
    },
  })
```

## Full example

```rescript
open Teelm

type state = {
  count: int,
  auto: bool,
}

type msg =
  | Inc
  | Dec
  | DelayedInc
  | ToggleAuto
  | Reset

let init = noFx({count: 0, auto: false})

let update = (state, msg) =>
  switch msg {
  | Inc =>
    {...state, count: state.count + 1}->noFx

  | Dec =>
    {...state, count: state.count - 1}->noFx

  | DelayedInc =>
    state->withFx([
      Teelm_Fx.delay(500, Inc),
      Teelm_Fx.log("Delayed increment"),
    ])

  | ToggleAuto =>
    {...state, auto: !state.auto}->noFx

  | Reset =>
    {count: 0, auto: false}->noFx
  }

let subscriptions = state => [
  state.auto ? Some(Teelm_Subs.interval(1000, Inc)) : None,
]

let view = (state, dispatch) =>
  <div className="card">
    <h1>{text("Counter")}</h1>

    <div>
      {TeelmJsx.int(state.count)}
    </div>

    <button onClick={_ => dispatch(Dec)}>
      {text("-1")}
    </button>

    <button onClick={_ => dispatch(Inc)}>
      {text("+1")}
    </button>

    <button onClick={_ => dispatch(DelayedInc)}>
      {text("+1 after 500ms")}
    </button>

    <button onClick={_ => dispatch(ToggleAuto)}>
      {text(state.auto ? "Stop" : "Auto +1/s")}
    </button>

    <button onClick={_ => dispatch(Reset)}>
      {text("Reset")}
    </button>
  </div>

let start = node =>
  App.make({
    init,
    update,
    view,
    subscriptions,
    node,
    debug: true,
  })
```

## Development

Install dependencies:

```sh
npm install
```

Build:

```sh
npm run build
```

Clean:

```sh
npm run clean
```

Watch:

```sh
npx rescript build -w
```

## Local GitHub installation

Before publishing to npm, you can install directly from GitHub:

```sh
npm install github:the-man-with-a-golden-mind/rescript-teelm
```

or pin a branch/tag:

```sh
npm install github:the-man-with-a-golden-mind/rescript-teelm#main
npm install github:the-man-with-a-golden-mind/rescript-teelm#v0.1.0
```

Then add it to `bs-dependencies` as usual:

```json
{
  "bs-dependencies": ["rescript-teelm"]
}
```

## Publishing

Before publishing, make sure `package.json` does not contain local-only dependencies such as:

```json
{
  "teelm": "link:.."
}
```

Use a real npm version instead:

```json
{
  "dependencies": {
    "teelm": "^0.1.2"
  }
}
```

Then publish:

```sh
npm publish
```

## License

MIT
