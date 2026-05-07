@module("teelm/fx")
external delay: (int, 'msg) => Teelm.Effect.t<'msg> = "delay"

@module("teelm/fx")
external navigate: (string, ~replace: bool=?) => Teelm.Effect.t<'msg> = "navigate"

@module("teelm/fx")
external log: 'a => Teelm.Effect.t<'msg> = "log"

@module("teelm/fx")
external dispatchMsg: 'msg => Teelm.Effect.t<'msg> = "dispatchMsg"

/* ── Local storage ──────────────────────────────────────────── */

@module("teelm/fx")
external storageSet: (string, string) => Teelm.Effect.t<'msg> = "storageSet"

/* ── HTTP ───────────────────────────────────────────────────── */

type httpConfig<'t, 'msg> = {
  url: string,
  decoder: Teelm_Decode.decoder<'t>,
  toMsg: result<'t, Teelm_Fx_Types.httpError> => 'msg,
  expect?: [#json | #text],
  timeoutMs?: int,
}

type httpConfigInternal<'t, 'msg> = {
  url: string,
  decoder: Teelm_Decode.internalDecoder<'t>,
  toMsg: Teelm.Result.teelm<'t, Teelm_Fx_Types.httpError> => 'msg,
  expect?: [#json | #text],
  timeoutMs?: int,
}

@module("teelm/fx")
external httpInternal: httpConfigInternal<'t, 'msg> => Teelm.Effect.t<'msg> = "http"

let http = (config: httpConfig<'t, 'msg>): Teelm.Effect.t<'msg> =>
  httpInternal({
    url: config.url,
    decoder: config.decoder->Teelm_Decode.toInternal,
    toMsg: teelmResult => teelmResult->Teelm.Result.fromTeelm->config.toMsg,
    expect: ?config.expect,
    timeoutMs: ?config.timeoutMs,
  })
