import Foundation

/// Naming is confined to new objects. Existing names are read to avoid collisions and are never rewritten.
enum GeneratedNames {
    static func nextNumber(
        among names: [String], englishPrefix: String, translatedPrefix: String, replacingOccurrences: Bool = false,
    ) -> Int {
        var known = Set([englishPrefix, translatedPrefix])
        if translatedPrefix != englishPrefix {
            let translated = translatedPrefix.trimmingCharacters(in: .whitespaces)
            known.formUnion([translated, translated + " "])
        }
        let prefixes = known.sorted { $0.count > $1.count }
        let numbers = names.compactMap { name -> Int? in
            if replacingOccurrences {
                return Int(prefixes.reduce(name) { $0.replacingOccurrences(of: $1, with: "") })
            }
            return prefixes.compactMap { prefix -> Int? in
                guard name.hasPrefix(prefix) else { return nil }
                return Int(name.dropFirst(prefix.count))
            }.max()
        }
        return (numbers.max() ?? 0) + 1
    }
}
