import Testing

@testable import IETF_RFC_6750

enum `Bearer Challenge Quoting Tests` {}

extension `Bearer Challenge Quoting Tests` {
    @Suite
    struct `Bearer challenge quoting` {
        @Test
        func `a comma inside a quoted value survives a round trip`() throws {
            let challenge = IETF.RFC.`6750`.Bearer.Challenge(
                realm: "api, v2",
                error: .invalidToken,
                errorDescription: "The access token expired, renew it"
            )
            let parsed = try IETF.RFC.`6750`.Bearer.Challenge.parse(from: challenge.wwwAuthenticateHeaderValue())
            #expect(parsed == challenge)
        }

        @Test
        func `an unknown auth-param is kept by its name`() throws {
            let header = #"Bearer error_description="see x=\"1\"", Custom_Param="v""#
            let parsed = try IETF.RFC.`6750`.Bearer.Challenge.parse(from: header)

            #expect(parsed.errorDescription == #"see x="1""#)
            #expect(parsed.parameters == ["custom_param": "v"])
        }

        @Test
        func `a quote or backslash in the realm is escaped and restored`() throws {
            let challenge = IETF.RFC.`6750`.Bearer.Challenge(realm: #"say "hi" \ bye"#)
            let header = challenge.wwwAuthenticateHeaderValue()

            #expect(header == #"Bearer realm="say \"hi\" \\ bye""#)
            #expect(try IETF.RFC.`6750`.Bearer.Challenge.parse(from: header) == challenge)
        }

        @Test
        func `other parameters are written after the named ones, in the order of their names`() throws {
            let challenge = IETF.RFC.`6750`.Bearer.Challenge(realm: "example", parameters: ["b": "2", "a": #"1, "one""#, "c": ""])
            let header = challenge.wwwAuthenticateHeaderValue()

            #expect(header == #"Bearer realm="example", a="1, \"one\"", b="2", c="""#)
            #expect(try IETF.RFC.`6750`.Bearer.Challenge.parse(from: header) == challenge)
        }

        @Test
        func `a comma after an escaped quote stays in the value, and empty or nameless parts are left out`() throws {
            let parsed = try IETF.RFC.`6750`.Bearer.Challenge.parse(from: #"bearer , REALM = "x", realm= "a\",b" ,,token68, scope=read,"#)

            #expect(parsed == IETF.RFC.`6750`.Bearer.Challenge(realm: #"a",b"#, scope: "read", parameters: ["realm ": "x"]))
        }

        @Test
        func `a value that starts with a combining mark is read back as it was written`() throws {
            let challenge = IETF.RFC.`6750`.Bearer.Challenge(realm: "\u{301},\"\u{301}")

            #expect(try IETF.RFC.`6750`.Bearer.Challenge.parse(from: challenge.wwwAuthenticateHeaderValue()) == challenge)
        }

        @Test
        func `parameters keep their order-independent meaning`() throws {
            let parsed = try IETF.RFC.`6750`.Bearer.Challenge.parse(
                from: #"Bearer error="invalid_token", realm="example", scope="read write""#
            )
            #expect(parsed == IETF.RFC.`6750`.Bearer.Challenge(realm: "example", scope: "read write", error: .invalidToken))
        }
    }
}
