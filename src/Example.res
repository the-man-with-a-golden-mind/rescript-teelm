open Teelm

type state = {
  count: int,
  auto: bool,
  lastKey: string,
  mouseX: int,
  mouseY: int,
  width: int,
  height: int,
  frameCount: int,
  lastTickMs: float,
  decodeStatus: string,
  visibilityStatus: string,
}

type msg =
  | Inc
  | Dec
  | DelayedInc
  | ToggleAuto
  | Reset
  | PersistCount
  | LogSomething
  | RunDecodeSmokeTest
  | DelayedDispatchSmokeTest
  | KeyDown(string)
  | MouseMoved(int, int)
  | Resized(int, int)
  | AnimationFrame(float)
  | TickWithNow(float)
  | VisibilityChanged

let init =
  noFx({
    count: 0,
    auto: false,
    lastKey: "none",
    mouseX: 0,
    mouseY: 0,
    width: 0,
    height: 0,
    frameCount: 0,
    lastTickMs: 0.0,
    decodeStatus: "not run",
    visibilityStatus: "unknown",
  })

let decodeSmokeTest = (): result<string, string> => {
  let decoder = Teelm_Decode.field("name", Teelm_Decode.string)

  Teelm_Decode.fromJsonString(decoder, "{\"name\":\"Teelm\"}")
}

let update = (state, msg) => {
  switch msg {
  | Inc =>
    {...state, count: state.count + 1}->noFx

  | Dec =>
    {...state, count: state.count - 1}->noFx

  | DelayedInc =>
    state->withFx([
      Teelm_Fx.delay(500, Inc),
      Teelm_Fx.log("Scheduled delayed increment"),
    ])

  | ToggleAuto =>
    let nextAuto = !state.auto

    {
      ...state,
      auto: nextAuto,
    }->withFx([
      Teelm_Fx.log(nextAuto ? "Auto mode enabled" : "Auto mode disabled"),
      Teelm_Fx.storageSet("teelm-example-auto", nextAuto ? "true" : "false"),
    ])

  | Reset =>
    {
      count: 0,
      auto: false,
      lastKey: "none",
      mouseX: 0,
      mouseY: 0,
      width: state.width,
      height: state.height,
      frameCount: 0,
      lastTickMs: 0.0,
      decodeStatus: "not run",
      visibilityStatus: state.visibilityStatus,
    }->withFx([
      Teelm_Fx.storageSet("teelm-example-count", "0"),
      Teelm_Fx.log("Reset counter"),
    ])

  | PersistCount =>
    state->withFx([
      Teelm_Fx.storageSet("teelm-example-count", state.count->Int.toString),
      Teelm_Fx.log("Persisted count to localStorage"),
    ])

  | LogSomething =>
    state->withFx([
      Teelm_Fx.log({
        "message": "Hello from teelm ReScript bindings",
        "count": state.count,
        "auto": state.auto,
      }),
    ])

  | RunDecodeSmokeTest =>
    switch decodeSmokeTest() {
    | Ok(name) =>
      {
        ...state,
        decodeStatus: "Ok(" ++ name ++ ")",
      }->withFx([
        Teelm_Fx.log("Decode smoke test passed"),
      ])

    | Error(error) =>
      {
        ...state,
        decodeStatus: "Error(" ++ error ++ ")",
      }->withFx([
        Teelm_Fx.log("Decode smoke test failed: " ++ error),
      ])
    }

  | DelayedDispatchSmokeTest =>
    state->withFx([
      Teelm_Fx.dispatchMsg(Inc),
      Teelm_Fx.delay(250, Inc),
      Teelm_Fx.log("dispatchMsg + delay smoke test"),
    ])

  | KeyDown(key) =>
    {...state, lastKey: key}->noFx

  | MouseMoved(x, y) =>
    {...state, mouseX: x, mouseY: y}->noFx

  | Resized(width, height) =>
    {...state, width: width, height: height}->noFx

  | AnimationFrame(_now) =>
    {...state, frameCount: state.frameCount + 1}->noFx

  | TickWithNow(now) =>
    {...state, lastTickMs: now, count: state.count + 1}->noFx

  | VisibilityChanged =>
    {
      ...state,
      visibilityStatus: "visibilitychange fired",
    }->withFx([
      Teelm_Fx.log("visibilitychange event fired"),
    ])
  }
}

let subscriptions = state => {
  [
    state.auto ? Some(Teelm_Subs.interval(1000, Inc)) : None,
    state.auto ? Some(Teelm_Subs.intervalWithNow(2000, now => TickWithNow(now))) : None,
    state.auto ? Some(Teelm_Subs.onAnimationFrame(now => AnimationFrame(now))) : None,

    Some(Teelm_Subs.onKeyDown((key, _event) => KeyDown(key))),
    Some(Teelm_Subs.onMouseMove((x, y) => MouseMoved(x, y))),
    Some(Teelm_Subs.onResize((width, height) => Resized(width, height))),
    Some(Teelm_Subs.onEvent("visibilitychange", _event => VisibilityChanged)),
  ]
}

let view = (state, dispatch) => {
  <div className="card bg-base-100 shadow-xl max-w-2xl mx-auto mt-16">
    <div className="card-body items-center text-center">
      <h1 className="card-title text-2xl font-bold">
        {text("Counter")}
      </h1>

      <p className="text-base-content/60 text-sm mb-4">
        {text("Effects, subscriptions, JSX, decoders, and lifecycle hooks (ReScript)")}
      </p>

      <div className="text-7xl font-extralight tabular-nums my-4">
        {TeelmJsx.int(state.count)}
      </div>

      <div className="flex gap-2 flex-wrap justify-center">
        <button className="btn btn-outline btn-sm" onClick={_ => dispatch(Dec)}>
          {text("- 1")}
        </button>

        <button className="btn btn-outline btn-sm" onClick={_ => dispatch(Inc)}>
          {text("+ 1")}
        </button>

        <button className="btn btn-outline btn-sm" onClick={_ => dispatch(DelayedInc)}>
          {text("+1 after 500ms")}
        </button>

        <button className="btn btn-outline btn-sm" onClick={_ => dispatch(DelayedDispatchSmokeTest)}>
          {text("dispatchMsg + delay")}
        </button>
      </div>

      <div className="flex gap-2 flex-wrap justify-center mt-2">
        <button
          className={state.auto ? "btn btn-primary btn-sm" : "btn btn-outline btn-sm"}
          onClick={_ => dispatch(ToggleAuto)}>
          {text(state.auto ? "Stop auto" : "Auto subscriptions")}
        </button>

        <button className="btn btn-ghost btn-sm" onClick={_ => dispatch(Reset)}>
          {text("Reset")}
        </button>

        <button className="btn btn-ghost btn-sm" onClick={_ => dispatch(PersistCount)}>
          {text("Persist")}
        </button>

        <button className="btn btn-ghost btn-sm" onClick={_ => dispatch(LogSomething)}>
          {text("Log")}
        </button>

        <button className="btn btn-secondary btn-sm" onClick={_ => dispatch(RunDecodeSmokeTest)}>
          {text("Decode Ok/Error")}
        </button>
      </div>

      <div className="divider">
        {text("Smoke test status")}
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-2 text-left w-full text-sm">
        <div className="rounded-box bg-base-200 p-3">
          <div className="font-bold">
            {text("Keyboard subscription")}
          </div>

          <div>
            {text("lastKey: ")}
            {text(state.lastKey)}
          </div>
        </div>

        <div className="rounded-box bg-base-200 p-3">
          <div className="font-bold">
            {text("Mouse subscription")}
          </div>

          <div>
            {text("x: ")}
            {TeelmJsx.int(state.mouseX)}
            {text(" y: ")}
            {TeelmJsx.int(state.mouseY)}
          </div>
        </div>

        <div className="rounded-box bg-base-200 p-3">
          <div className="font-bold">
            {text("Resize subscription")}
          </div>

          <div>
            {text("width: ")}
            {TeelmJsx.int(state.width)}
            {text(" height: ")}
            {TeelmJsx.int(state.height)}
          </div>
        </div>

        <div className="rounded-box bg-base-200 p-3">
          <div className="font-bold">
            {text("Animation frame")}
          </div>

          <div>
            {text("frameCount: ")}
            {TeelmJsx.int(state.frameCount)}
          </div>
        </div>

        <div className="rounded-box bg-base-200 p-3">
          <div className="font-bold">
            {text("intervalWithNow")}
          </div>

          <div>
            {text("lastTickMs: ")}
            {TeelmJsx.float(state.lastTickMs)}
          </div>
        </div>

        <div className="rounded-box bg-base-200 p-3">
          <div className="font-bold">
            {text("Decoder native result")}
          </div>

          <div>
            {text("decodeStatus: ")}
            {text(state.decodeStatus)}
          </div>
        </div>

        <div className="rounded-box bg-base-200 p-3 md:col-span-2">
          <div className="font-bold">
            {text("Custom event subscription")}
          </div>

          <div>
            {text("visibilityStatus: ")}
            {text(state.visibilityStatus)}
          </div>
        </div>
      </div>

      {state.auto
        ? <div className="mt-4 flex gap-2 justify-center">
            <span className="badge badge-primary">
              {text("AUTO")}
            </span>

            <span className="badge badge-outline">
              {text("interval")}
            </span>

            <span className="badge badge-outline">
              {text("intervalWithNow")}
            </span>

            <span className="badge badge-outline">
              {text("animationFrame")}
            </span>
          </div>
        : TeelmJsx.null}
    </div>
  </div>
}

let start = node => {
  App.make({
    init: init,
    update: update,
    view: view,
    subscriptions: subscriptions,
    node: node,
    debug: true,
    onMount: _ctx => {
      Js.Console.log("teelm app mounted")
    },
    afterRender: _ctx => {
      ()
    },
  })
}
