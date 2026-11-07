import Foundation
import RedlampEngineAPI
import RedlampRecipes
import Testing

struct RecipePresentationMetadataTests {
    @Test func `presentation metadata leaves diagnostic identity unchanged`() {
        let canonical = RecipeIssue(.warning, "basic.contrast was clamped to +100")
        let presented = RecipeIssue(.warning, canonical.message, presentation: .init(
            code: "recipe.issue.clamped-value", template: "%@ was clamped to %@",
            arguments: ["basic.contrast", "+100"],
        ))
        #expect(presented == canonical)
        #expect(Set([canonical, presented]).count == 1)
        #expect(presented.description == "warning: basic.contrast was clamped to +100")
    }

    @Test func `validation keeps clamping and canonical messages alongside presentation arguments`() {
        let recipe = Recipe(
            id: "local/presentation", name: "My Custom Name", group: "User Group", includes: [.tone],
            settings: RecipeSettings(values: [.contrast: 200]),
        )
        let (validated, issues) = RecipeValidator.validate(recipe)
        #expect(validated.name == recipe.name)
        #expect(validated.settings.values[.contrast] == 100)
        let issue = issues.first { $0.presentation?.code == "recipe.issue.clamped-value" }
        #expect(issue?.message == "basic.contrast was clamped to +100")
        #expect(issue?.presentation?.arguments == ["basic.contrast", "+100"])
    }

    @Test func `import error metadata does not replace canonical failure text`() {
        let error = LightroomPresetError.unsupportedProcessVersion("5.7")
        let file = URL(fileURLWithPath: "/tmp/User Preset.xmp")
        let summary = RecipeImportSummary(items: [.init(file: file, outcome: .failed(error.description), error: error)])
        #expect(summary
            .failures ==
            ["User Preset.xmp: Lightroom process version 5.7 predates Process 2012, whose sliders Redlamp maps"])
        #expect(summary.items.first?.error as? LightroomPresetError == error)
    }
}
