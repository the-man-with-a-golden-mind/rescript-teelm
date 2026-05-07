// Teelm.res — ReScript bindings for teelm

module VNode = {
  /*
    Needed for JSX DOM props:
    JsxDOM.domProps uses Jsx.element for children.
  */
  type t = Jsx.element
}

module Dispatch = {
  type t<'msg> = 'msg => unit
}

module Effect = {
  type t<'msg>
}

module Cmd = {
  type t<'msg>

  @module("teelm")
  external none: t<'msg> = "none"

  @module("teelm")
  external batch: array<t<'msg>> => t<'msg> = "batch"

  @module("teelm")
  external map: (t<'a>, 'a => 'b) => t<'b> = "mapCmd"
}

module Sub = {
  type t<'msg>
  type maybe<'msg> = option<t<'msg>>
  type list<'msg> = array<maybe<'msg>>

  @module("teelm")
  external map: (maybe<'a>, 'a => 'b) => maybe<'b> = "mapSub"

  @module("teelm")
  @variadic
  external batch: array<list<'msg>> => list<'msg> = "batchSubs"

  let some = sub => Some(sub)
  let none = None
}

type updateResult<'state, 'msg> = ('state, Cmd.t<'msg>)

@module("teelm")
external noFx: 'state => updateResult<'state, 'msg> = "noFx"

@module("teelm")
@variadic
external withFx: ('state, array<Effect.t<'msg>>) => updateResult<'state, 'msg> = "withFx"

module Maybe = {
  type justPayload<'a> = {
    value: 'a,
  }

  @tag("tag")
  type teelm<'a> =
    | @as("Just") Just_(justPayload<'a>)
    | @as("Nothing") Nothing_

  let toTeelm = (option: option<'a>): teelm<'a> =>
    switch option {
    | Some(value) => Just_({value: value})
    | None => Nothing_
    }

  let fromTeelm = (maybe: teelm<'a>): option<'a> =>
    switch maybe {
    | Just_({value: value}) => Some(value)
    | Nothing_ => None
    }
}

module Result = {
  type okPayload<'ok> = {
    value: 'ok,
  }

  type errPayload<'err> = {
    error: 'err,
  }

  @tag("tag")
  type teelm<'ok, 'err> =
    | @as("Ok") Ok_(okPayload<'ok>)
    | @as("Err") Err_(errPayload<'err>)

  let toTeelm = (result: result<'ok, 'err>): teelm<'ok, 'err> =>
    switch result {
    | Ok(value) => Ok_({value: value})
    | Error(error) => Err_({error: error})
    }

  let fromTeelm = (result: teelm<'ok, 'err>): result<'ok, 'err> =>
    switch result {
    | Ok_({value: value}) => Ok(value)
    | Err_({error: error}) => Error(error)
    }
}

module App = {
  type config<'state, 'msg> = {
    init: updateResult<'state, 'msg>,
    update: ('state, 'msg) => updateResult<'state, 'msg>,
    view: ('state, Dispatch.t<'msg>) => VNode.t,
    subscriptions?: 'state => Sub.list<'msg>,
    node: Dom.element,
    onMount?: {"state": 'state, "dispatch": Dispatch.t<'msg>, "node": Dom.element} => unit,
    afterRender?: {
      "state": 'state,
      "prevState": option<'state>,
      "dispatch": Dispatch.t<'msg>,
      "node": Dom.element,
    } => unit,
    onUnmount?: {"state": 'state, "node": Dom.element} => unit,
    debug?: bool,
    freezeState?: bool,
  }

  type instance<'state, 'msg> = {
    dispatch: Dispatch.t<'msg>,
    getState: unit => 'state,
    destroy: unit => unit,
  }

  @module("teelm")
  external make: config<'state, 'msg> => instance<'state, 'msg> = "app"
}

@module("teelm")
@variadic
external h: (string, Nullable.t<{..}>, array<VNode.t>) => VNode.t = "h"

@module("teelm")
external text: string => VNode.t = "text"

@module("teelm")
external memo: ('props => VNode.t, 'props) => VNode.t = "memo"

@module("teelm")
external lazy_: ('data => VNode.t, 'data) => VNode.t = "lazy"

@module("teelm")
external mapDispatch: (Dispatch.t<'b>, 'a => 'b) => Dispatch.t<'a> = "mapDispatch"

let createElement = (tag, props, children) => h(tag, Nullable.fromOption(props), children)
let jsx = createElement
