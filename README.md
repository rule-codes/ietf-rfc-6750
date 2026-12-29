# ietf-rfc-6750

An independent implementation of IETF RFC 6750. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you send or accept OAuth 2.0 bearer tokens over HTTP: building or reading the Authorization header, the access_token form or query parameter, and the WWW-Authenticate challenge a resource server returns.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-6750", branch: "main")`
- `.product(name: "IETF RFC 6750", package: "ietf-rfc-6750")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 6750` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_6750

- `IETF.RFC.6750` (enum)
- `IETF.RFC.6750.Bearer` (struct)
- `IETF.RFC.6750.Bearer.B64Token` (struct)
- `IETF.RFC.6750.Bearer.Challenge` (struct)
- `IETF.RFC.6750.Bearer.Error` (enum)
- `IETF.RFC.6750.Bearer.ErrorCode` (enum)
- `IETF.RFC.6750.QueryItem` (struct)
