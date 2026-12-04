import Testing

@testable import IETF_RFC_6750

enum `IETF.RFC.6750.Bearer.B64Token Tests` {}

extension `IETF.RFC.6750.Bearer.B64Token Tests` {
    @Suite
    struct `Bearer B64Token Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `IETF.RFC.6750.Bearer.B64Token Tests`.`Bearer B64Token Tests`.Unit {
    @Test
    func `Valid b64token strings conform`() {

        #expect(IETF.RFC.`6750`.Bearer.B64Token.isConformant("mF_9.B5f-4.1JqM"))
        #expect(IETF.RFC.`6750`.Bearer.B64Token.isConformant("abcXYZ0189-._~+/"))
        #expect(IETF.RFC.`6750`.Bearer.B64Token.isConformant("QWxhZGRpbg=="))
        #expect(IETF.RFC.`6750`.Bearer.B64Token.isConformant("a"))
        #expect(IETF.RFC.`6750`.Bearer.B64Token.isConformant("a="))
    }

    @Test
    func `Invalid b64token strings do not conform`() {
        #expect(!IETF.RFC.`6750`.Bearer.B64Token.isConformant(""))
        #expect(!IETF.RFC.`6750`.Bearer.B64Token.isConformant("="))
        #expect(!IETF.RFC.`6750`.Bearer.B64Token.isConformant("=="))
        #expect(!IETF.RFC.`6750`.Bearer.B64Token.isConformant("ab=cd"))
        #expect(!IETF.RFC.`6750`.Bearer.B64Token.isConformant("token with spaces"))
        #expect(!IETF.RFC.`6750`.Bearer.B64Token.isConformant("has!bang"))
        #expect(!IETF.RFC.`6750`.Bearer.B64Token.isConformant("tökén"))
    }

    @Test
    func `B64Token validating init round-trips through Bearer`() throws {
        let token = try IETF.RFC.`6750`.Bearer.B64Token("mF_9.B5f-4.1JqM")

        #expect(token.rawValue == "mF_9.B5f-4.1JqM")

        let bearer = IETF.RFC.`6750`.Bearer(b64token: token)
        #expect(bearer.token == "mF_9.B5f-4.1JqM")
        #expect(bearer.authorizationHeaderValue() == "Bearer mF_9.B5f-4.1JqM")

        let parsed = try IETF.RFC.`6750`.Bearer.parse(from: bearer.authorizationHeaderValue())

        #expect(parsed.token == token.rawValue)
    }

    @Test
    func `B64Token validating init rejects non-grammar input`() {
        #expect(throws: IETF.RFC.`6750`.Bearer.Error.self) {
            try IETF.RFC.`6750`.Bearer.B64Token("has!bang")
        }
        #expect(throws: IETF.RFC.`6750`.Bearer.Error.self) {
            try IETF.RFC.`6750`.Bearer.B64Token("")
        }
        #expect(throws: IETF.RFC.`6750`.Bearer.Error.self) {
            try IETF.RFC.`6750`.Bearer.B64Token("ab=cd")
        }
    }
}
