/*
  Public decoder returns native ReScript result:
    Ok(value)
    Error(message)

  Internally, teelm expects JS-shaped:
    {tag: "Ok", value}
    {tag: "Err", error}
*/

type decoder<'a> = unknown => result<'a, string>

type internalDecoder<'a> = unknown => Teelm.Result.teelm<'a, string>

let toInternal = (decoder: decoder<'a>): internalDecoder<'a> =>
  raw => decoder(raw)->Teelm.Result.toTeelm

let fromInternal = (decoder: internalDecoder<'a>): decoder<'a> =>
  raw => decoder(raw)->Teelm.Result.fromTeelm

@module("teelm/functional")
@scope("Decode")
external stringInternal: internalDecoder<string> = "string"

@module("teelm/functional")
@scope("Decode")
external numberInternal: internalDecoder<float> = "number"

@module("teelm/functional")
@scope("Decode")
external booleanInternal: internalDecoder<bool> = "boolean"

@module("teelm/functional")
@scope("Decode")
external unknownInternal: internalDecoder<unknown> = "unknown"

@module("teelm/functional")
@scope("Decode")
external arrayInternal: internalDecoder<'a> => internalDecoder<array<'a>> = "array"

@module("teelm/functional")
@scope("Decode")
external fieldInternal: (string, internalDecoder<'a>) => internalDecoder<'a> = "field"

@module("teelm/functional")
@scope("Decode")
external atInternal: (array<string>, internalDecoder<'a>) => internalDecoder<'a> = "at"

@module("teelm/functional")
@scope("Decode")
external optionalInternal: internalDecoder<'a> => internalDecoder<option<'a>> = "optional"

@module("teelm/functional")
@scope("Decode")
external mapInternal: (internalDecoder<'a>, 'a => 'b) => internalDecoder<'b> = "map"

@module("teelm/functional")
@scope("Decode")
external andThenInternal: (
  internalDecoder<'a>,
  'a => internalDecoder<'b>,
) => internalDecoder<'b> = "andThen"

@module("teelm/functional")
@scope("Decode")
external fromJsonStringInternal: internalDecoder<'a> => string => Teelm.Result.teelm<'a, string> =
  "fromJsonString"

/* Public native-result decoders */

let string: decoder<string> = fromInternal(stringInternal)
let number: decoder<float> = fromInternal(numberInternal)
let boolean: decoder<bool> = fromInternal(booleanInternal)
let unknown: decoder<unknown> = fromInternal(unknownInternal)

let array = (item: decoder<'a>): decoder<array<'a>> =>
  item->toInternal->arrayInternal->fromInternal

let field = (key: string, inner: decoder<'a>): decoder<'a> =>
  fieldInternal(key, inner->toInternal)->fromInternal

let at = (path: array<string>, inner: decoder<'a>): decoder<'a> =>
  atInternal(path, inner->toInternal)->fromInternal

/*
  Original teelm optional returns T | undefined.
  In ReScript, expose it as option<T>.
*/
let optional = (inner: decoder<'a>): decoder<option<'a>> =>
  optionalInternal(inner->toInternal)->fromInternal

let map = (inner: decoder<'a>, fn: 'a => 'b): decoder<'b> =>
  mapInternal(inner->toInternal, fn)->fromInternal

let andThen = (inner: decoder<'a>, fn: 'a => decoder<'b>): decoder<'b> => {
  let fnInternal = value => fn(value)->toInternal
  andThenInternal(inner->toInternal, fnInternal)->fromInternal
}

let fromJsonString = (decoder: decoder<'a>, text: string): result<'a, string> =>
  fromJsonStringInternal(decoder->toInternal)(text)->Teelm.Result.fromTeelm

/* Helpers for custom decoders */

let succeed = (value: 'a): decoder<'a> =>
  _raw => Ok(value)

let fail = (message: string): decoder<'a> =>
  _raw => Error(message)
