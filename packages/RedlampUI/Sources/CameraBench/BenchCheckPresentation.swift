import Foundation
import RedlampEngineAPI
import RedlampRecipes

extension BenchCheck {
    var localizedSummary: String {
        guard let presentation,
              CameraBenchChecks.presentationTemplates[presentation.key] == presentation.template,
              CameraBenchChecks.presentationArgumentCounts[presentation.key] == presentation.arguments.count,
              presentation.canonicalText == summary else { return summary }
        let format = RedlampLocalization.bundle.localizedString(
            forKey: presentation.key, value: presentation.template, table: "Auxiliary",
        )
        return presentation.arguments.isEmpty ? format
            : String(format: format, arguments: presentation.arguments.map { $0 as CVarArg })
    }
}
