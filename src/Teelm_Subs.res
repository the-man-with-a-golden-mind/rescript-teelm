open Teelm

type url
type event = Dom.event
type keyboardEvent = Dom.keyboardEvent
type eventTarget = Dom.eventTarget
type cleanup = unit => unit

/*
  Runtime shape teelm Sub:
  [runner, props]

  Teelm typuje to po swojej stronie jako Sub<'msg>, ale runtime'owo
  jest to tuple: runner + props. Dlatego make jest świadomie unsafe.
*/
type runner<'msg, 'props> = (Dispatch.t<'msg>, 'props) => cleanup

external unsafeCast: 'a => 'b = "%identity"

let make = (runner: runner<'msg, 'props>, props: 'props): Sub.t<'msg> =>
  unsafeCast((runner, props))

/* ── Built-in teelm subscriptions ───────────────────────────── */

@module("teelm/subs")
external interval: (int, 'msg) => Sub.t<'msg> = "interval"

@module("teelm/subs")
external intervalWithNow: (int, float => 'msg) => Sub.t<'msg> = "interval"

@module("teelm/subs")
external onKeyDown: ((string, keyboardEvent) => 'msg) => Sub.t<'msg> = "onKeyDown"

@module("teelm/subs")
external onKeyUp: ((string, keyboardEvent) => 'msg) => Sub.t<'msg> = "onKeyUp"

@module("teelm/subs")
external onMouseMove: ((int, int) => 'msg) => Sub.t<'msg> = "onMouseMove"

@module("teelm/subs")
external onResize: ((int, int) => 'msg) => Sub.t<'msg> = "onResize"

@module("teelm/subs")
external onUrlChange: (url => 'msg) => Sub.t<'msg> = "onUrlChange"

@module("teelm/subs")
external onAnimationFrame: (float => 'msg) => Sub.t<'msg> = "onAnimationFrame"

@module("teelm/subs")
external onEvent: (string, event => 'msg) => Sub.t<'msg> = "onEvent"

@module("teelm/subs")
external onEventOnTarget: (string, event => 'msg, eventTarget) => Sub.t<'msg> = "onEvent"

/* ── WebSocket subscription ─────────────────────────────────── */

type websocketProtocols

module WebSocket = {
  type props<'msg, 'data> = {
    url: string,
    protocols?: websocketProtocols,
    onMessage: 'data => 'msg,
    onOpen?: unit => 'msg,
    onClose?: unit => 'msg,
    onError?: event => 'msg,
  }

  @module("teelm/subs")
  external make: props<'msg, 'data> => Sub.t<'msg> = "websocket"
}

/* ── Custom DOM event subscriptions ─────────────────────────── */

@send
external addEventListener: (eventTarget, string, event => unit) => unit = "addEventListener"

@send
external removeEventListener: (eventTarget, string, event => unit) => unit = "removeEventListener"

type eventProps<'msg> = {
  target: eventTarget,
  eventName: string,
  toMsg: event => 'msg,
}

let event = (~target, ~eventName, ~toMsg): Sub.t<'msg> => {
  let runner = (dispatch: Dispatch.t<'msg>, props: eventProps<'msg>) => {
    let handler = (e: event) => {
      dispatch(props.toMsg(e))
    }

    props.target->addEventListener(props.eventName, handler)

    () => {
      props.target->removeEventListener(props.eventName, handler)
    }
  }

  make(runner, {
    target,
    eventName,
    toMsg,
  })
}
