type element = Jsx.element

type component<'props> = Jsx.component<'props>
type componentLike<'props, 'return> = Jsx.componentLike<'props, 'return>

@module("teelm/jsx-runtime")
external jsx: (component<'props>, 'props) => element = "jsx"

@module("teelm/jsx-runtime")
external jsxs: (component<'props>, 'props) => element = "jsxs"

@module("teelm/jsx-runtime")
external jsxKeyed: (component<'props>, 'props, ~key: string=?, @ignore unit) => element = "jsx"

@module("teelm/jsx-runtime")
external jsxsKeyed: (component<'props>, 'props, ~key: string=?, @ignore unit) => element = "jsxs"

external array: array<element> => element = "%identity"

@val
external null: element = "null"

let string = Teelm.text
let int = value => Teelm.text(Int.toString(value))
let float = value => Teelm.text(Float.toString(value))

type fragmentProps = {
  children?: element,
}

@module("teelm/jsx-runtime")
external jsxFragment: component<fragmentProps> = "Fragment"

module Elements = {
  type props = JsxDOM.domProps

  @module("teelm/jsx-runtime")
  external jsx: (string, props) => element = "jsx"

  @module("teelm/jsx-runtime")
  external jsxs: (string, props) => element = "jsxs"

  @module("teelm/jsx-runtime")
  external jsxKeyed: (string, props, ~key: string=?, @ignore unit) => element = "jsx"

  @module("teelm/jsx-runtime")
  external jsxsKeyed: (string, props, ~key: string=?, @ignore unit) => element = "jsxs"

  external someElement: element => option<element> = "%identity"
}
