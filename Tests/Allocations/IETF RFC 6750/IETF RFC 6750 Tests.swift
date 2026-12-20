#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import IETF_RFC_6750
    import Testing

    extension Allocations {
        static let b64token: IETF.RFC.`6750`.Bearer.B64Token = {
            do throws(IETF.RFC.`6750`.Bearer.Error) {
                return try IETF.RFC.`6750`.Bearer.B64Token("mF_9.B5f-4.1JqM")
            } catch {
                fatalError(error.description)
            }
        }()
        static let bearer = IETF.RFC.`6750`.Bearer(b64token: b64token)

        static let json = Data(#"{"token":"mF_9.B5f-4.1JqM"}"#.utf8)
        static let decoder = JSONDecoder()

        @Test
        func `Bearer.init(from:) decodes its token through the decoder`() {
            // CEILING: measured with JSONDecoder, whose containers and strings make the allocations.
            Self.record("IETF.RFC.`6750`.Bearer.init(from:)", expected: 10) {
                do {
                    Benchmark.consume(try Self.decoder.decode(IETF.RFC.`6750`.Bearer.self, from: Self.json))
                } catch {
                    Issue.record("decoding failed")
                }
            }
        }

        @Test
        func `Bearer.B64Token.isConformant(_:) reads the bytes of its string`() {
            Self.record("IETF.RFC.`6750`.Bearer.B64Token.isConformant(_:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`6750`.Bearer.B64Token.isConformant("mF_9.B5f-4.1JqM"))
            }
        }

        @Test
        func `Bearer.init(b64token:) shares the token's string`() {
            Self.record("IETF.RFC.`6750`.Bearer.init(b64token:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`6750`.Bearer(b64token: Self.b64token))
            }
        }

        @Test
        func `Bearer.authorizationHeaderValue() builds one string`() {
            // CEILING: the header value is one new string.
            Self.record("IETF.RFC.`6750`.Bearer.authorizationHeaderValue()", expected: 1) {
                Benchmark.consume(Self.bearer.authorizationHeaderValue())
            }
        }

        @Test
        func `Bearer.formParameter() shares the token's string`() {
            Self.record("IETF.RFC.`6750`.Bearer.formParameter()", expected: 0) {
                Benchmark.consume(Self.bearer.formParameter())
            }
        }

        @Test
        func `Bearer.queryParameter() shares the token's string`() {
            Self.record("IETF.RFC.`6750`.Bearer.queryParameter()", expected: 0) {
                Benchmark.consume(Self.bearer.queryParameter())
            }
        }
    }
#endif
