import Foundation

extension String {
    var isValidLehighEmail: Bool {
        let trimmed = self.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return trimmed.hasSuffix("@lehigh.edu") && trimmed.count > "@lehigh.edu".count
    }

    var isValidEmail: Bool {
        let pattern = "[A-Z0-9a-z._%+\\-]+@[A-Za-z0-9.\\-]+\\.[A-Za-z]{2,}"
        return range(of: pattern, options: .regularExpression) != nil
    }

    var isValidPassword: Bool {
        return count >= 7
    }

    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
