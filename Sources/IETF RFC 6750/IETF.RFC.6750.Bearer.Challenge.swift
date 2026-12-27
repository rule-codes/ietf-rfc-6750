import Product_Macro

extension IETF.RFC.`6750`.Bearer {

    @Memberwise
    @frozen public struct Challenge: Hashable {
        @Default(nil)
        public let realm: String?
        @Default(nil)
        public let scope: String?
        @Default(nil)
        public let error: ErrorCode?
        @Default(nil)
        public let errorDescription: String?
        @Default([String: String]())
        public let parameters: [String: String]
    }
}

extension IETF.RFC.`6750`.Bearer.Challenge {

    public func wwwAuthenticateHeaderValue() -> String {
        var components: [String] = []

        if let realm {
            components.append("realm=\(Self.quoted(realm))")
        }

        if let scope {
            components.append("scope=\(Self.quoted(scope))")
        }

        if let errorCode = error {
            components.append("error=\(Self.quoted(errorCode.rawValue))")
        }

        if let errorDescription {
            components.append("error_description=\(Self.quoted(errorDescription))")
        }

        for (name, value) in parameters.sorted(by: { $0.key < $1.key }) {
            components.append("\(name)=\(Self.quoted(value))")
        }

        return components.isEmpty ? "Bearer" : "Bearer " + components.joined(separator: ", ")
    }

    public static func parse(
        from headerValue: String
    ) throws(IETF.RFC.`6750`.Bearer.Error) -> IETF.RFC.`6750`.Bearer.Challenge {
        let trimmed = String(headerValue.trimming(where: { $0.isWhitespace }))

        guard trimmed.lowercased().hasPrefix("bearer") else {
            throw IETF.RFC.`6750`.Bearer.Error.invalidRequest(
                "WWW-Authenticate header must start with 'Bearer'"
            )
        }

        var rest = trimmed.dropFirst(6)
        var realm: String?
        var scope: String?
        var error: IETF.RFC.`6750`.Bearer.ErrorCode?
        var errorDescription: String?
        var other: [String: String] = [:]

        while !rest.isEmpty {
            let parameter = Self.parameter(of: &rest).trimming(where: { $0.isWhitespace })
            guard let equals = parameter.utf8.firstIndex(of: UInt8(ascii: "=")) else { continue }
            let name = parameter[..<equals].lowercased()
            let value = Self.unquoted(parameter[parameter.utf8.index(after: equals)...].trimming(where: { $0.isWhitespace }))
            switch name {
            case "realm": realm = value
            case "scope": scope = value
            case "error": error = IETF.RFC.`6750`.Bearer.ErrorCode(rawValue: value)
            case "error_description": errorDescription = value
            default: other[name] = value
            }
        }

        return IETF.RFC.`6750`.Bearer.Challenge(
            realm: realm,
            scope: scope,
            error: error,
            errorDescription: errorDescription,
            parameters: other
        )
    }

    private static func parameter(of rest: inout Substring) -> Substring {
        var quoted = false
        var escaped = false
        let parameter = rest.utf8.prefix { byte in
            if escaped {
                escaped = false
            } else if quoted, byte == UInt8(ascii: "\\") {
                escaped = true
            } else if byte == UInt8(ascii: "\"") {
                quoted = !quoted
            }
            return quoted || byte != UInt8(ascii: ",")
        }
        rest = Substring(rest.utf8.dropFirst(parameter.count).dropFirst())
        return Substring(parameter)
    }

    private static func unquoted(_ value: Substring) -> String {
        let units = value.utf8
        guard units.count >= 2, units.first == UInt8(ascii: "\""), units.last == UInt8(ascii: "\"") else { return String(value) }
        let content = units.dropFirst().dropLast()
        guard content.contains(UInt8(ascii: "\\")) else { return String(Substring(content)) }
        var result: [UInt8] = []
        result.reserveCapacity(content.count)
        var escaped = false
        for unit in content {
            if !escaped, unit == UInt8(ascii: "\\") {
                escaped = true
            } else {
                result.append(unit)
                escaped = false
            }
        }
        return String(decoding: result, as: UTF8.self)
    }
}

extension IETF.RFC.`6750`.Bearer.Challenge {

    fileprivate static func quoted(_ value: String) -> String {
        guard value.utf8.contains(where: isEscaped) else { return "\"\(value)\"" }
        var result: [UInt8] = []
        for unit in value.utf8 {
            if isEscaped(unit) { result.append(UInt8(ascii: "\\")) }
            result.append(unit)
        }
        return "\"\(String(decoding: result, as: UTF8.self))\""
    }

    private static func isEscaped(_ unit: UInt8) -> Bool {
        unit == UInt8(ascii: "\"") || unit == UInt8(ascii: "\\")
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`6750`.Bearer.Challenge: Codable {}
#endif
