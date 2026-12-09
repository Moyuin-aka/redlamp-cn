#!/usr/bin/env python3
"""Validate reviewed display lookup domains and helper call sites. --refresh records this source audit."""
import argparse
import ast
import hashlib
import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ROOT / 'docs/i18n/dynamic-lookups.json'
UI = ROOT / 'packages/RedlampUI/Sources'
AREAS = ['Inspector', 'Editor', 'Sidebar', 'DesignSystem', 'Recipes', 'FocusStack', 'Welcome', 'WhatsNew', 'Feedback', 'CameraBench', 'Acknowledgements', 'Settings', 'Model']
PANELS = ['Panels/MetadataPanelView.swift', 'Panels/KeywordingPanelView.swift', 'Panels/KeywordingViews.swift', 'Panels/PhotoPanelView.swift', 'Judging/RawHistogramView.swift']
HELPERS = {'developText': 'Develop', 'auxiliaryText': 'Auxiliary', 'libraryPanelText': 'LibraryUI', 'DesignLocalization.text': 'Design', 'BuiltInPresentation.text': 'BuiltIns', 'localizedDiagnosticReason': 'Auxiliary', 'RedlampLocalization.shellTitle': 'Shell', 'localizedEditingError': 'Auxiliary', 'FoundThingText.display': 'Develop', 'localizedRecipeSectionName': 'Auxiliary', 'localizedCameraProfileSectionName': 'Auxiliary'}
INVARIANTS = {'RGB', 'HSL', 'DNG', 'JPEG', 'ISO', 'A', 'B', 'R', 'G', 'L', 'sRGB', 'Redlamp', 'ACROS', 'Reala Ace'}


def read(path):
    return (ROOT / path).read_text()


def quoted(source):
    return re.findall(r'"([^"\\\n]*)"', source)


def block(source, start):
    depth = 1
    i = start
    while i < len(source) and depth:
        if source[i] == '"':
            i += 1
            while i < len(source):
                if source[i] == '\\': i += 2
                elif source[i] == '"':
                    i += 1
                    break
                else: i += 1
            continue
        if source[i] == '{': depth += 1
        elif source[i] == '}': depth -= 1
        i += 1
    return source[start:i - 1]


def enum_labels(paths):
    keys = set()
    for path in paths:
        source = read(path)
        for match in re.finditer(r'\bvar (?:name|title): String\s*\{', source):
            for label in re.finditer(r'(?:case[^\n]*:|return)\s*"([^"\\\n]+)"', block(source, match.end())):
                if re.search('[A-Za-z]', label[1]): keys.add(label[1])
        for match in re.finditer(r'case\s+\w+\s*=\s*"([A-Z][^"\\\n]+)"', source): keys.add(match[1])
    return keys - INVARIANTS


def literal_set(path, marker):
    source = read(path)
    pattern = re.escape(marker).replace('<String>', '(?:<String>)?')
    match = re.search(pattern, source)
    if match is None:
        raise ValueError(f'{path}: missing literal set marker {marker!r}')
    source = source[match.end():]
    source = source[source.index('[') + 1:source.index(']')]
    values = set(quoted(source))
    if not values:
        raise ValueError(f'{path}: literal set {marker!r} is empty')
    return values


def sources():
    files = [p for area in AREAS for p in (UI / area).rglob('*.swift')]
    files += list((ROOT / 'packages/RedlampDesign/Sources').rglob('*.swift'))
    files += [UI / 'Library' / name for name in PANELS]
    files += [UI / 'Export/ExportActions.swift']
    return sorted(set(files))


def helper_sites():
    rows = []
    pattern = re.compile(r'\b(' + '|'.join(re.escape(h) for h in HELPERS) + r')\b')
    for path in sources():
        source = path.read_text()
        ordinal = {}
        for match in pattern.finditer(source):
            line_start = source.rfind('\n', 0, match.start()) + 1
            prefix = source[line_start:match.start()]
            if prefix.lstrip().startswith('//') or re.search(r'\bfunc\s*$', prefix): continue
            tail = source[match.end():]
            if tail.lstrip().startswith('('):
                start = match.end() + len(tail) - len(tail.lstrip()) + 1
                depth, end = 1, start
                while end < len(source) and depth:
                    if source[end] == '(': depth += 1
                    elif source[end] == ')': depth -= 1
                    end += 1
                argument = source[start:end - 1]
            elif tail.lstrip().startswith(')'):
                argument = '<function reference>'
            else: continue
            argument = ' '.join(argument.split())
            relative = str(path.relative_to(ROOT))
            signature = (relative, match[1], argument)
            ordinal[signature] = ordinal.get(signature, 0) + 1
            identity = '\0'.join(signature) + '\0' + str(ordinal[signature])
            rows.append({'id': hashlib.sha256(identity.encode()).hexdigest()[:16], 'path': relative, 'line': source.count('\n', 0, match.start()) + 1, 'helper': match[1], 'table': HELPERS[match[1]], 'argument': argument, 'policy': policy(relative, match[1], argument)})
    return rows


def policy(path, helper, arg):
    if helper == 'localizedEditingError': return 'Typed EngineError/MaskComputationError/ApplePhotosOriginals failure projection; unknown/provider errors retain original fallback.'
    if helper == 'FoundThingText.display': return 'Closed OWLv2 scene-label switch; tags/prompts stay original and unknown future labels pass through.'
    if helper in ['localizedRecipeSectionName','localizedCameraProfileSectionName']: return 'Reserved section marker or stable recipe identity / typed profile-group guard; imported/user group names bypass.'
    if '/DesignSystem/ChoiceMenu.swift' in path: return 'All current MenuChoice conformers are declared built-in enums; Treatment uses a semantic override.'
    if '/FocusStack/' in path: return 'Fixed merge strategy enum display label, with canonical strategy raw value unchanged.'
    if helper == 'BuiltInPresentation.text': return 'Known built-in id/version plus canonical-name/summary equality; renamed/imported/user text bypasses lookup.'
    if helper == 'localizedDiagnosticReason': return 'Closed save/sidecar reason whitelist; unknown provider errors pass through.'
    if helper == 'RedlampLocalization.shellTitle': return 'Keymap.reserved canonical action-use label; encoded bindings remain unchanged.'
    if helper == 'libraryPanelText': return 'ColorLabel enum or fixed hours/minutes/seconds accessibility unit, never custom metadata.'
    if helper == 'DesignLocalization.text':
        if 'ThemeCatalog' in path: return 'ThemeCatalog family id and canonical display-name equality guard.'
        if 'SubsectionHeader' in path: return 'Canonical section title only when localizesTitle is true; user mask headers explicitly opt out.'
        return 'ParameterCatalog labels, SettingsItem labels or fixed panel/header titles from app constructors.'
    if 'RecipeImportErrorPresentation' in path: return 'Explicit static-error whitelist or anchored numeric parser diagnostic; unknown text stays verbatim.'
    if 'LightroomNotePresentation' in path: return 'Known complete converter sentences or anchored generated templates; embedded names/numeric values are preserved.'
    if 'ModelInfo+Presentation' in path: return 'Bundled model id and canonical-purpose equality guard.'
    if 'BuiltInPresentation' in path: return 'Reserved section marker or all recipes have matching built-in id/group; camera sections use typed profile groups; user/imported groups bypass.'
    if 'HistoryAction+Symbol' in path: return 'Action metadata plus exact built-in title/enum match; unknown titles and user-valued fields bypass; mask names interpolate verbatim.'
    if 'ParameterNames' in path or 'AdjustmentSearch' in path: return 'Canonical ParameterID, band, grading range, panel, or fixed subgroup label; English aliases retained separately.'
    if 'ParameterSlider' in path: return 'Canonical spec/group title with explicit user-title opt-out; supplied slider label remains verbatim.'
    if 'AuxiliaryLocalization' in path: return 'Closed diagnostic whitelist before entering the generic display gateway.'
    if 'CameraProfileIssueText' in path: return 'Closed parser-wrapper whitelist; file/profile names and technical details remain raw.'
    if 'Acknowledgements.swift' in path: return 'Only two app-owned licence-link descriptors; official licence/product titles bypass lookup.'
    if '/Acknowledgements/' in path: return 'App-owned fixed component use/note/introduction or trademark-category label; bodies and official names stay verbatim.'
    if 'FeedbackArea' in path: return 'Immutable encoded feedback catalog display projection; encoded fields and canonical path remain unchanged.'
    if '/Feedback/' in path: return 'Feedback Kind/Frequency or IssueStatus fixed enum label; user report titles and bodies bypass.'
    if 'FirmwareFailurePresentation' in path: return 'FirmwareSimulation fixed enum; ACROS/Reala Ace proper names bypass; modelName/id stay canonical.'
    if '/Recipes/' in path: return 'Fixed FilmSlot/filter/settings-group/BaseLookGroups labels; imported/custom recipe names use guarded identity accessors.'
    if '/CameraBench/' in path: return 'BenchCondition/answer/check known labels; unknown diagnostic check ids bypass.'
    if '/Progress/' in path: return 'Stage state or PauseReason enum display label; canonical log formatters are unchanged.'
    if '/Inspector/' in path or '/Editor/' in path: return 'Known inspector enum/spec/group label; profile/user names bypass. ChoiceMenu conformers are all declared built-in enums.'
    if '/Sidebar/' in path: return 'Closed placeholder whitelist or known panel/menu label; group labels use display metadata and raw ids remain unchanged.'
    if '/Model/' in path: return 'Known enum-derived display/default name or fixed reproduction-control labels; history/log producers remain canonical.'
    return 'REVIEW_REQUIRED'


def producers():
    groups = []
    def add(table, name, keys, paths, boundary):
        keys = sorted(set(keys) - INVARIANTS)
        groups.append({'table': table, 'producer': name, 'keys': keys, 'sources': paths, 'sourceDigests': {p: hashlib.sha256(read(p).encode()).hexdigest() for p in paths if (ROOT / p).is_file()}, 'boundary': boundary})
    spec = 'packages/RedlampEngineAPI/Sources/ParameterSpec.swift'
    labels = quoted(read(spec).split('public enum ParameterCatalog', 1)[1])
    for table in ['Develop', 'Design']: add(table, 'ParameterCatalog.spec.label', labels, [spec], 'Canonical labels copied as display keys only; ParameterSpec and IDs are unchanged.')
    enum_paths = ['packages/RedlampEngineAPI/Sources/' + x + '.swift' for x in ['ParameterID', 'Geometry', 'Rendering', 'Retouch', 'BorderLayout', 'Masks', 'WhiteBalance', 'LensProfileChoice', 'EditRecipe']]
    enum_paths += ['packages/RedlampUI/Sources/Model/' + x + '.swift' for x in ['EditorTypes', 'EditorModel+CropOverlays', 'EditorModel+Objects', 'EditorModel+Heal']]
    enum_paths += ['packages/RedlampUI/Sources/Inspector/' + x + '.swift' for x in ['ToneCurvePanel', 'ColorPanels']]
    add('Develop', 'Known inspector enum name/title and choice raw-value DISPLAY aliases', enum_labels(enum_paths) | {'Erase'}, enum_paths, 'Enum raw values, symbols and identifiers are never changed; only display consumers lookup these labels.')
    find = 'packages/RedlampUI/Sources/Inspector/FoundThingText.swift'
    find_keys = re.findall(r'String\(\s*localized:\s*"(findThing\.[^"]+)"',read(find))
    add('Develop','CameraProfileLook typed tooltip presentation',['A camera profile for the %@, read from %@.',"Adobe's camera profile for the %@, read from %@.","A look over the camera's %@, read from %@.","Adobe's look over the camera's %@, read from %@.",'allows copying',"may be embedded where it's used",'is never to be embedded','has no restrictions',' Its embed policy %@; Redlamp never copies or embeds it.',' Redlamp leaves out what it sets besides its tables: %@.'],['packages/RedlampEngineAPI/Sources/CameraProfileLook.swift','packages/RedlampEngine/Sources/AdobeProfileLook.swift','packages/RedlampUI/Sources/Inspector/CameraProfilePresentation.swift'],'Optional in-memory metadata only; canonical-summary equality guard, descriptor equality/hash unchanged, user names/paths/raw settings preserved. No profile parsing/calibration/table changes.')
    add('Develop','OWLv2 scene object labels (display only)',find_keys,[find,'research/prototypes/masking/convert_owlv2.py'],'Semantic keys preserve detector tags/prompts; trash is scene garbage and can is a container. Unknown future labels bypass.')
    menu = {'Spot','Person','Object','Rectangle','Brush','Erase','Parametric','Point','Color','Point Color','Hue','Saturation','Luminance','All','Remove','Heal','Clone','Content-Aware','Generative','B&W','treatment.color'}
    add('Develop', 'MenuChoice conformers', menu, ['packages/RedlampUI/Sources/Inspector/MenuChoices.swift','packages/RedlampUI/Sources/DesignSystem/ChoiceMenu.swift'], 'All conformers are built-in enums. Treatment.color uses semantic key treatment.color; generic Color remains a color-control label.')
    add('Develop', 'GradingRange.name (rawValue.capitalized)', ['Shadows','Midtones','Highlights','Global'], ['packages/RedlampEngineAPI/Sources/ParameterID.swift'], 'Canonical grading ids remain lowercase; these are display names.')
    add('Develop', 'ColorBand.name', ['Red','Orange','Yellow','Green','Aqua','Blue','Purple','Magenta'], ['packages/RedlampEngineAPI/Sources/ParameterID.swift'], 'Fixed color-band enum, not custom color-label names.')
    add('Develop','New duplicate mask-name suffix',['mask.duplicateName'],['packages/RedlampUI/Sources/Model/EditorModel+Masking.swift'],'New copies only; the original user name is one unmodified format argument, with English/default %@ Copy.')
    add('Develop','Bounded mask/retouch history projections',['Duplicate %@','Duplicate and Invert %@','Show Only %@','New Source','Add to Object','Spot %@'],['packages/RedlampUI/Sources/Sidebar/HistoryAction+Symbol.swift','packages/RedlampUI/Sources/Model/EditorModel+Masking.swift','packages/RedlampUI/Sources/Model/EditorModel+Heal.swift'],'Typed retouch enum/spot labels or exact snapshot mask-name matches. Prefix ambiguity and deleted/unknown payloads stay raw. Canonical history producers are unchanged.')
    add('Develop','Grouped parameter display-name format',['parameter.groupedName'],['packages/RedlampUI/Sources/Model/ParameterNames.swift','packages/RedlampUI/Sources/Model/AdjustmentSearch.swift'],'Scoped en format %@ %@ / zh %@%@ only for canonical parameter components. Stored displayName and exact original English search context/terms are unchanged.')
    parameter_names = 'packages/RedlampUI/Sources/Model/ParameterNames.swift'
    add('Develop', 'ParameterID special display names', quoted(read(parameter_names).split('private static let names:',1)[1]), [parameter_names], 'Canonical displayName stays English for persisted history; localizedDisplayName is presentation-only.')
    adjustment = 'packages/RedlampUI/Sources/Model/AdjustmentSearch.swift'
    subgroup = read(adjustment).split('static let groups:',1)[1].split('\n    ]',1)[0]
    add('Develop', 'AdjustmentSearch fixed subgroup labels', quoted(subgroup), [adjustment], 'English context and synonyms remain exact original aliases; localized labels append.')
    selection = 'packages/RedlampEngineAPI/Sources/SettingsSelection.swift'
    checklist = set(re.findall(r'SettingsItem\(\s*"[^"\\]*",\s*"([^"\\]*)"',read(selection)))
    checklist.update(re.findall(r'SettingsGroup\(id:\s*"[^"\\]*",\s*name:\s*"([^"\\]*)"',read(selection)))
    for table in ['Develop','Design']: add(table,'SettingsItem/SettingsGroup fixed checklist labels',checklist,[selection],'App checklist/edited-item names, never photographer metadata or mask names.')
    history = 'packages/RedlampUI/Sources/Sidebar/HistoryAction+Symbol.swift'
    add('Develop','History exact built-in title whitelist',literal_set(history,'private static let builtInTitles'),[history],'Known exact titles/actions only; unknown legacy titles remain unchanged. Before/after only known typed enum choices are projected.')
    heads = {'Tone','Presence','Sharpening','Noise Reduction','Profile','Defringe','Manual','Post-Crop Vignetting','Grain','Halation','Bloom','Light Leak','Dust & Scratches','Camera Recipe','Shadows','Red Primary','Green Primary','Blue Primary','Region','Point Color','Components, applied top to bottom','Shift','Uniformity','Range','Midtones','Global'}
    for table in ['Develop','Design']: add(table,'Canonical subsection/group headings',heads,['packages/RedlampUI/Sources/Inspector/AppKit/PanelRows.swift','packages/RedlampUI/Sources/DesignSystem/ParameterSlider.swift','packages/RedlampUI/Sources/Inspector/PointColorControls.swift','packages/RedlampUI/Sources/Inspector/MaskingPanel.swift','packages/RedlampUI/Sources/Inspector/AppKit/MasksPanelView.swift','packages/RedlampDesign/Sources/Controls/SubsectionHeaderView.swift','packages/RedlampDesign/Sources/Controls/SliderRowView.swift','packages/RedlampDesign/Sources/Controls/PanelSectionView.swift'],'Canonical titles stay unchanged for id/reset/history; user mask-name headers opt out of localization.')
    add('Develop','Sidebar closed placeholders',['No snapshots','No matching Base Looks','No matching recipes','Looks and film stocks are in Base Looks'],['packages/RedlampUI/Sources/Sidebar/AppKit/SidebarCellView.swift'],'Unknown placeholder/provider text is not a lookup key.')
    theme = 'packages/RedlampDesign/Sources/Themes/ThemeCatalog.swift'
    themes = re.findall(r'(?:family\("[^"\n]+", |displayName: )"([^"\n]+)"',read(theme))
    add('Design','ThemeCatalog family display names',themes,[theme],'Family id and canonical-name equality guard; custom families/names bypass.')
    feedback = 'packages/RedlampUI/Sources/Feedback/FeedbackAreaCatalog.swift'
    feedback_keys = re.findall(r'Feedback(?:Area|Feature)\(\s*"[^"\\]*",\s*"([^"\\]*)"',read(feedback)) + re.findall(r'summary:\s*"([^"\\]*)"',read(feedback))
    add('Auxiliary','Feedback catalog display projection',feedback_keys,[feedback,'packages/RedlampUI/Sources/Feedback/FeedbackArea.swift'],'Encoded titles, summaries, issue label IDs and canonical path remain unchanged; localized aliases append to search.')
    choice_paths = ['packages/RedlampUI/Sources/Feedback/FeedbackReport.swift','packages/RedlampEngineAPI/Sources/CameraBenchReport.swift']
    add('Auxiliary','Feedback and Camera Bench fixed choice titles',enum_labels(choice_paths),choice_paths,'Fixed enum labels only; report payload fields and raw choice ids are unchanged.')
    bench = 'packages/RedlampUI/Sources/CameraBench/CameraBenchView.swift'
    bench_labels = re.findall(r'case\s+"[^"\\]*":\s*"([^"\\]*)"',read(bench))
    add('Auxiliary','Camera Bench known check titles',bench_labels,[bench],'Unknown check ids bypass; canonical title function still serves diagnostic reports.')
    add('Auxiliary','IssueStatus summary/badge',['Open','Closed as completed','Closed as not planned','Closed as a duplicate','Closed','Removed','Completed','Not planned','Duplicate'],['packages/RedlampUI/Sources/Feedback/FeedbackHistory.swift'],'Remote issue title/body/milestone stays provider/user text.')
    card = 'packages/RedlampRecipes/Sources/CameraRecipeCard.swift'
    slot = read(card).split('public enum FilmSlot',1)[1].split('public var summary',1)[0]
    slot_names = re.findall(r'case[^\n]*:\s*"([^"\\]+)"',slot)
    add('Auxiliary','FilmSlot and FirmwareSimulation UI names',slot_names+['ACROS + Yellow','ACROS + Red','ACROS + Green'],[card,'packages/RedlampRecipes/Sources/Firmware/FirmwareLook.swift'],'Fixed enum/known firmware recipe/reference id; ACROS/Reala Ace proper names bypass. modelName and encoded ids remain unchanged.')
    recipe_sources = ['packages/RedlampRecipes/Sources/StarterPack.swift','packages/RedlampRecipes/Sources/StarterPackLooks.swift','packages/RedlampRecipes/Sources/BorderRecipes.swift','packages/RedlampRecipes/Sources/Film/MoodLooks.swift','packages/RedlampRecipes/Sources/Film/FilmLookCatalog.swift']
    section_names = {'Favorites','My Recipes','Installed','In This Photo','Adobe Raw','Camera Matching','Your Profiles','Creative','Film Styles','Film Stocks','Firmware Model','Fujifilm LUTs','Imported','Reproduction'}
    for path in recipe_sources: section_names.update(re.findall(r'group:\s*"([^"\\]+)"|static let group = "([^"\\]+)"',read(path)))
    section_names = {name for entry in section_names for name in (entry if isinstance(entry,tuple) else [entry]) if name}
    add('Auxiliary','App-owned recipe/look section labels',section_names,recipe_sources+['packages/RedlampUI/Sources/Recipes/BuiltInPresentation.swift','packages/RedlampUI/Sources/Recipes/BaseLookFolders.swift'],'Reserved marker or stable built-in recipe/group identity; user/imported group names bypass. Expansion/group ids stay canonical.')
    recipe = 'packages/RedlampRecipes/Sources/Recipe.swift'
    part = read(recipe).split('public enum RecipeSettingGroup',1)[1].split('public struct RecipeSettings',1)[0]
    add('Auxiliary','RecipeSettingGroup.name',re.findall(r'case[^\n]*:\s*"([^"\\]+)"',part),[recipe],'Fixed settings-group enum, not recipe names.')
    bench_checks = 'packages/RedlampRecipes/Sources/Bench/CameraBenchChecks.swift'
    bench_keys = re.findall(r'\(\s*"(cameraBench\.summary\.[^"]+)",',read(bench_checks).split('static let definitions:',1)[1])
    add('Auxiliary','BenchCheck nonpersistent display summary metadata',bench_keys,['packages/RedlampEngineAPI/Sources/CameraBenchReport.swift',bench_checks,'packages/RedlampUI/Sources/CameraBench/BenchCheckPresentation.swift'],'Canonical summary/ID/version/measurements/check decisions unchanged; metadata excluded from Codable/hash/equality. UI key/template/arity and canonical-summary guards; stored/unknown report data bypasses.')
    add('Auxiliary','Generated name localized prefixes',['generated.maskPrefix','generated.versionPrefix'],['packages/RedlampUI/Sources/Model/GeneratedNames.swift','packages/RedlampUI/Sources/Model/GeneratedNames+Localization.swift'],'Only new names; existing English/translated/user names are read to choose collision-safe numbering, never rewritten.')
    add('Settings','Last Rename generated cache preset',['Last Rename'],['packages/RedlampUI/Sources/Settings/NamingPresets.swift'],'Known last-rename id and canonical-name equality for display; new default localizes, custom/saved user names bypass.')
    add('Auxiliary','Focus stack merge strategy labels',['Auto','Smooth','Detail'],['packages/RedlampUI/Sources/FocusStack/StackWorkspaceView.swift'],'Fixed strategy enum; merge algorithms and raw values unchanged.')
    add('Auxiliary','StageRail.State and PauseReason',['done','under way','to come','stopped','Low Power Mode is on','The Mac is cooling down'],['packages/RedlampUI/Sources/DesignSystem/Progress/StageRail.swift','packages/RedlampUI/Sources/DesignSystem/Progress/ProgressPace.swift'],'Only UI uses localized words; canonical log formatters remain unchanged.')
    add('Auxiliary','Closed diagnostic reason whitelist',literal_set('packages/RedlampUI/Sources/Recipes/AuxiliaryLocalization.swift','let known: Set<String>'),['packages/RedlampUI/Sources/Recipes/AuxiliaryLocalization.swift'],'Unknown provider errors and diagnostic values remain verbatim.')
    issue = 'packages/RedlampRecipes/Sources/RecipeValidator.swift'
    codes = re.findall(r'code: "(recipe\.issue\.[^"]+)"',read(issue))
    add('Auxiliary','RecipeIssue.Presentation code',codes,[issue,'packages/RedlampUI/Sources/Recipes/RecipeImportErrorPresentation.swift'],'Whitelisted nonpersistent code/template/args; canonical message equality guard; raw parameter id retained beside display label; message/equality/hash unchanged.')
    errors = 'packages/RedlampUI/Sources/Recipes/RecipeImportErrorPresentation.swift'
    add('Auxiliary','LookTableImportError fixed reason strings',literal_set(errors,'private static func localizedTableReason'),[errors],'Closed literal set plus explicit anchored numeric templates; unknown strings remain unchanged.')
    add('Auxiliary','CameraProfileIssueText fixed wrappers',literal_set('packages/RedlampUI/Sources/Model/CameraProfileIssueText.swift','let known ='),['packages/RedlampUI/Sources/Model/CameraProfileIssueText.swift'],'Only known explanatory wrappers; filenames/profile names/raw technical details remain unchanged.')
    note = 'packages/RedlampUI/Sources/Recipes/LightroomNotePresentation.swift'
    # The source set is JSON-compatible Swift literals generated from native converter constants.
    body = read(note).split('private static let known:',1)[1].split('\n    ]',1)[0]
    notes = [json.loads(m[0]) for m in re.finditer(r'"(?:\\.|[^"\\])*"',body)]
    add('Auxiliary','Lightroom converter complete fixed note sentences',notes,[note,'packages/RedlampRecipes/Sources/LightroomPresetMapping.swift'],'Known complete sentences and anchored generated wrappers; raw setting keys and embedded user names/numeric values are preserved.')
    registry = sorted(str(p.relative_to(ROOT)) for p in (ROOT/'packages/RedlampMasking/Resources/Models').glob('*.json'))
    add('Auxiliary','Bundled ModelInfo purpose by stable id/canonical equality',[json.loads(read(p))['purpose'] for p in registry],registry+['packages/RedlampUI/Sources/Acknowledgements/ModelInfo+Presentation.swift'],'Only known app model purposes; names, license identifiers, dataset labels and unknown model metadata remain verbatim.')
    ack = 'packages/RedlampUI/Sources/Acknowledgements/Acknowledgements.swift'
    literals = []
    for pattern in [r'public static let redlampNotice = (""".*?""")',r'(?:use|note): (""".*?"""|"(?:\\.|[^"\\])*")']:
        literals += [m[1] for m in re.finditer(pattern,read(ack),re.S)]
    probe = 'import Foundation\nlet a: [String] = ['+','.join(literals)+']\nprint(String(data:try JSONEncoder().encode(a),encoding:.utf8)!)'
    values = json.loads(subprocess.run(['swift','-module-cache-path',str(ROOT/'build/i18n/ModuleCache'),'-e',probe],text=True,capture_output=True,check=True).stdout)
    add('Auxiliary','Acknowledgements app explanation fields',values,[ack],'App-written introductions/use/notes only, not license or copyright bodies.')
    add('Auxiliary','Acknowledgements descriptive licence links and trademark categories',["LibRaw's copyright notice",'MIT License, and the licences it includes','Apps and services','Films and papers','Cameras and their log formats'],[ack,'packages/RedlampUI/Sources/Acknowledgements/TrademarkNotices.swift'],'Official license/product titles and trademark/copyright notice bodies stay verbatim.')
    builtins = json.loads(read('docs/i18n/builtins-translation-input.json'))['entries']
    resource = 'packages/RedlampRecipes/Resources/BaseLooks/BaseLooks.json'
    resource_keys = {item[field] for item in json.loads(read(resource)) for field in ['name','summary'] if item.get(field)}
    add('BuiltIns','BaseLooks index names/summaries',resource_keys,[resource,'packages/RedlampUI/Sources/Recipes/BuiltInPresentation.swift'],'Stable reference id+version and canonical-field equality; imported/renamed names bypass.')
    add('BuiltIns','BuiltInRecipes/FilmLookCatalog/MaskEffect/MaskPreset immutable names/summaries/formats',[entry['key'] for entry in builtins],recipe_sources+['packages/RedlampUI/Sources/Recipes/BuiltInPresentation.swift','packages/RedlampEngineAPI/Sources/BaseLook.swift','packages/RedlampEngineAPI/Sources/MaskEffects.swift','packages/RedlampEngineAPI/Sources/MaskPresets.swift'],'Stable built-in identity plus canonical-field equality; payloads/resource hashes/raw ids unchanged.')
    add('LibraryUI','PhotoPanel ColorLabel and capture-time unit display',['Red','Yellow','Green','Blue','Purple','hours','minutes','seconds'],['packages/RedlampUI/Sources/Library/Panels/PhotoPanelView.swift','packages/RedlampUI/Sources/Library/Panels/MetadataPanelView.swift'],'Known system enums/units only; custom labels, EXIF and user metadata bypass.')
    keymap = 'packages/RedlampUI/Sources/Shortcuts/Keymap.swift'
    reserved = read(keymap).split('public static let reserved:',1)[1].split('\n    ]',1)[0]
    add('Shell','Keymap.reserved action-use names (external owner)',re.findall(r':\s*"([^"\\]+)"',reserved),[keymap],'Display-only Settings conflict projection; Keymap reserved data and bindings unchanged.')
    conformers = set(re.findall(r'extension ([\w.]+): MenuChoice',read('packages/RedlampUI/Sources/Inspector/MenuChoices.swift')))
    conformers.update(re.findall(r'enum (\w+):[^\n{]*MenuChoice',read('packages/RedlampUI/Sources/Inspector/MenuChoices.swift')))
    for group in groups:
        if group['producer']=='MenuChoice conformers': group['conformers']=sorted(conformers)
    return groups


def english_overrides():
    rows=[]
    pattern=re.compile(r'String\(\s*localized:\s*("(?:\\.|[^"\\])*"),\s*defaultValue:\s*("(?:\\.|[^"\\])*"),\s*table:\s*"([^"\n]+)"')
    for path in sources():
        source=path.read_text()
        for match in pattern.finditer(source):
            try: key,value=json.loads(match[1]),json.loads(match[2])
            except ValueError: continue
            rows.append({'table':match[3],'key':key,'english':value,'path':str(path.relative_to(ROOT))})
    return rows


def structured_english():
    rows=[]
    source=read('packages/RedlampRecipes/Sources/RecipeValidator.swift')
    for match in re.finditer(r'code:\s*"([^"]+)",\s*template: ("(?:\\.|[^"\\])*")',source):
        rows.append({'table':'Auxiliary','key':match[1],'english':json.loads(match[2]),'path':'packages/RedlampRecipes/Sources/RecipeValidator.swift'})
    source=read('packages/RedlampRecipes/Sources/Bench/CameraBenchChecks.swift').split('static let definitions:',1)[1]
    for match in re.finditer(r'\(\s*"(cameraBench\.summary\.[^"]+)",\s*("(?:\\.|[^"\\])*")',source):
        rows.append({'table':'Auxiliary','key':match[1],'english':json.loads(match[2]),'path':'packages/RedlampRecipes/Sources/Bench/CameraBenchChecks.swift'})
    return rows


def available(include_deltas=False):
    keys = {}
    for path in ROOT.glob('packages/*/Resources/*.xcstrings'):
        keys.setdefault(path.stem,set()).update(json.loads(path.read_text())['strings'])
    delta_paths = ['develop-delta.json','design-delta.json','auxiliary-delta.json','settings-delta.json','library-panels-delta.json','shell-additions.json']
    for name in (delta_paths if include_deltas else []):
        path = ROOT/'docs/i18n'/name
        if not path.exists(): continue
        data = json.loads(path.read_text())
        if isinstance(data,dict) and 'table' in data: keys.setdefault(data['table'],set()).update(e['key'] for e in data.get('entries',[]))
    return keys


def main():
    parser=argparse.ArgumentParser();parser.add_argument('--refresh',action='store_true');parser.add_argument('--include-deltas',action='store_true');args=parser.parse_args()
    if args.refresh:
        groups=producers()
        manifest={'gatewaySourceDigests':{p:hashlib.sha256(read(p).encode()).hexdigest() for p in ['packages/RedlampUI/Sources/Inspector/DevelopLocalization.swift','packages/RedlampUI/Sources/Recipes/AuxiliaryLocalization.swift','packages/RedlampDesign/Sources/DesignLocalization.swift','packages/RedlampUI/Sources/Localization/RedlampLocalization.swift','packages/RedlampUI/Sources/Model/EditingErrorPresentation.swift']},'scope':'Reviewed current app helper lookup domains and sites; annotations are manual review notes, not automated dataflow proof. Native literal calls are checked separately. Unknown/user/provider text is not a translation key.','producerGroups':groups,'englishOverrides':english_overrides()+structured_english(),'bundles':{'Design':'RedlampDesign','Develop':'RedlampUI','Auxiliary':'RedlampUI','BuiltIns':'RedlampUI','LibraryUI':'RedlampUI','Settings':'RedlampUI','Shell':'RedlampUI'},'helperCallSites':helper_sites(),'verbatimBoundaries':[{'path':'packages/RedlampUI/Sources/Inspector/MaskingPanel.swift','mustContain':'localizesTitle: false'},{'path':'packages/RedlampUI/Sources/Inspector/AppKit/MasksPanelView.swift','mustContain':'localizesTitle: false'}],'intentionalVerbatim':['Existing user/default mask/version/snapshot names are never rewritten; only new defaults localize.','Imported recipe/profile/group names and external release-feed content stay provider/user data.','License/copyright/trademark bodies and official product/license names stay original.','Raw identifiers, EXIF keys, query/naming grammar, symbols, keycaps, ratios and numeric-only readouts are invariant.','Unknown future error/report text stays verbatim rather than being parsed or globally translated.']}
        MANIFEST.write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')
    manifest=json.loads(MANIFEST.read_text());present=available(args.include_deltas);missing=[]
    for group in manifest['producerGroups']:
        for key in group['keys']:
            if key not in present.get(group['table'],set()): missing.append({'table':group['table'],'producer':group['producer'],'key':key})
    live_groups = groups if args.refresh else producers()
    live_domains = {(g['table'],g['producer']):set(g['keys']) for g in live_groups}
    domain_drift = [{'table':g['table'],'producer':g['producer']} for g in manifest['producerGroups'] if set(g['keys']) != live_domains.get((g['table'],g['producer']),set())]
    source_drift=[]
    for group in manifest['producerGroups']:
        for path,digest in group.get('sourceDigests',{}).items():
            if not (ROOT/path).is_file() or hashlib.sha256(read(path).encode()).hexdigest()!=digest:
                source_drift.append({'path':path,'producer':group['producer']})
    for path,digest in manifest.get('gatewaySourceDigests',{}).items():
        if not (ROOT/path).is_file() or hashlib.sha256(read(path).encode()).hexdigest()!=digest:
            source_drift.append({'path':path,'producer':'gateway implementation'})
    expected={r['id'] for r in manifest['helperCallSites']};current={r['id'] for r in helper_sites()}
    changed=sorted(expected.symmetric_difference(current))
    boundaries=[row for row in manifest['verbatimBoundaries'] if row['mustContain'] not in read(row['path'])]
    review=[r for r in manifest['helperCallSites'] if r['policy']=='REVIEW_REQUIRED']
    current_choices = next(g for g in live_groups if g['producer']=='MenuChoice conformers').get('conformers',[])
    declared_choices = next(g for g in manifest['producerGroups'] if g['producer']=='MenuChoice conformers').get('conformers',[])
    conformer_drift = current_choices != declared_choices
    api_codes=set(re.findall(r'code: "(recipe\.issue\.[^"]+)"',read('packages/RedlampRecipes/Sources/RecipeValidator.swift')))
    ui_codes=set(re.findall(r'"(recipe\.issue\.[^"]+)"',read('packages/RedlampUI/Sources/Recipes/RecipeImportErrorPresentation.swift').split('private static let presentationCodes:',1)[1].split(']',1)[0]))
    issue_code_drift = api_codes != ui_codes
    tree = ast.parse(read('research/prototypes/masking/convert_owlv2.py'))
    dataset = next(ast.literal_eval(node.value) for node in tree.body if isinstance(node,ast.Assign) and any(isinstance(target,ast.Name) and target.id=='THINGS' for target in node.targets))
    dataset_labels=set(item[0] if isinstance(item,(tuple,list)) else item for item in dataset)
    declared_find=literal_set('packages/RedlampUI/Sources/Inspector/FoundThingText.swift','canonicalLabels: Set<String>')
    find_label_drift = dataset_labels != declared_find
    result={'coverageScope':'catalogs-and-pending-deltas' if args.include_deltas else 'catalogs-only','producerGroups':len(manifest['producerGroups']),'declaredKeys':sum(len(g['keys']) for g in manifest['producerGroups']),'helperCallSites':len(expected),'missingKeys':missing,'producerDomainDrift':domain_drift,'producerSourceDrift':source_drift,'changedHelperSites':changed,'missingVerbatimBoundaries':boundaries,'unreviewedSites':review,'menuConformerDrift':conformer_drift,'issueCodeDrift':issue_code_drift,'findLabelDrift':find_label_drift}
    en_mismatches=[]
    for path in ROOT.glob('packages/*/Resources/*.xcstrings'):
        data=json.loads(path.read_text())['strings']
        for row in manifest.get('englishOverrides',[]):
            if row['table']!=path.stem or row['key'] not in data: continue
            value=data[row['key']].get('localizations',{}).get('en',{}).get('stringUnit',{}).get('value')
            if value is not None and value!=row['english']: en_mismatches.append({'table':path.stem,'key':row['key'],'expected':row['english'],'actual':value})
    result['englishOverrideMismatches']=en_mismatches
    def override_keys(rows):
        return {(row['table'], row['key'], row['path']) for row in rows}
    override_drift = sorted(override_keys(manifest.get('englishOverrides', []))
                            ^ override_keys(english_overrides() + structured_english()))
    result['englishOverrideDrift'] = override_drift
    out=ROOT/'build/i18n/dynamic-lookup-validation.json';out.parent.mkdir(parents=True,exist_ok=True);out.write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
    print(json.dumps(result,ensure_ascii=False))
    return bool(missing or domain_drift or changed or boundaries or review or conformer_drift or issue_code_drift or find_label_drift or en_mismatches or override_drift or source_drift)

if __name__=='__main__': raise SystemExit(main())
