@tag("tag")
type httpError =
  | @as("BadUrl") BadUrl({url: string})
  | @as("Timeout") Timeout
  | @as("NetworkError") NetworkError({message: string})
  | @as("BadStatus") BadStatus({status: int, statusText: string, body: string})
  | @as("BadBody") BadBody({reason: string, body: string})
