import Foundation

// MARK: - String Extensions

extension String {
    // MARK: - Padding & Alignment

    func paddedLeft(to width: Int, with character: Character = " ") -> String {
        guard count < width else { return self }
        return String(repeating: character, count: width - count) + self
    }

    func paddedRight(to width: Int, with character: Character = " ") -> String {
        guard count < width else { return self }
        return self + String(repeating: character, count: width - count)
    }

    func centered(in width: Int, with character: Character = " ") -> String {
        guard count < width else { return self }
        let totalPad = width - count
        let leftPad = totalPad / 2
        let rightPad = totalPad - leftPad
        return String(repeating: character, count: leftPad) + self + String(repeating: character, count: rightPad)
    }

    func truncated(to maxLength: Int, trailing: String = "...") -> String {
        guard count > maxLength else { return self }
        return String(prefix(maxLength - trailing.count)) + trailing
    }

    // MARK: - Case Helpers

    var titleCased: String {
        return split(separator: " ")
            .map { $0.prefix(1).uppercased() + $0.dropFirst().lowercased() }
            .joined(separator: " ")
    }

    var camelCased: String {
        let parts = components(separatedBy: CharacterSet.alphanumerics.inverted)
        return parts.enumerated().map { index, part in
            index == 0 ? part.lowercased() : part.titleCased
        }.joined()
    }

    // MARK: - Validation

    var isBlank: Bool {
        return trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var isNumeric: Bool {
        return !isEmpty && allSatisfy { $0.isNumber || $0 == "." || $0 == "-" }
    }

    // MARK: - Word Wrap

    func wordWrapped(at maxWidth: Int) -> [String] {
        guard !isEmpty else { return [""] }
        var lines: [String] = []
        var currentLine = ""

        for word in split(separator: " ").map(String.init) {
            if currentLine.isEmpty {
                currentLine = word
            } else if currentLine.count + 1 + word.count <= maxWidth {
                currentLine += " " + word
            } else {
                lines.append(currentLine)
                currentLine = word
            }
        }
        if !currentLine.isEmpty {
            lines.append(currentLine)
        }
        return lines
    }

    // MARK: - Repeat

    func repeated(_ times: Int) -> String {
        return String(repeating: self, count: max(0, times))
    }

    // MARK: - Box Drawing

    func boxed(width: Int? = nil, padding: Int = 1) -> String {
        let innerWidth = (width ?? count) + padding * 2
        let top    = "┌" + String(repeating: "─", count: innerWidth) + "┐"
        let bottom = "└" + String(repeating: "─", count: innerWidth) + "┘"
        let padStr = String(repeating: " ", count: padding)
        let middle = "│" + padStr + self.centered(in: innerWidth - padding * 2) + padStr + "│"
        return [top, middle, bottom].joined(separator: "\n")
    }
}

// MARK: - Optional String

extension Optional where Wrapped == String {
    var isNilOrEmpty: Bool {
        return self?.isBlank ?? true
    }

    var orEmpty: String {
        return self ?? ""
    }
}
