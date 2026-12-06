//
//  CustomFontView.swift
//  WebA11Y
//
//  Created by Cizzuk on 2026/01/17.
//

import SwiftUI

#if !os(visionOS)
    import WidgetKit
#endif

struct CustomFontView: View {
    @AppStorage("fontChange", store: userDefaults) var fontChange: Bool = false
    @AppStorage("fontFamily", store: userDefaults) var fontFamily: String = "system-ui, sans-serif"

    @AppStorage("disableEditFontFamilyFromShortcuts", store: userDefaults) var disableEditFontFamilyFromShortcuts: Bool = false

    var body: some View {
        List {
            Section {
                Toggle(isOn: $fontChange) {
                    IconLabel(icon: "textformat", text: "Custom Font")
                }
                .tint(.dropblue)
                #if !os(visionOS)
                    .onChange(of: fontChange) { _ in
                        if #available(iOS 18.0, macOS 26, *) {
                            ControlCenter.shared.reloadControls(ofKind: "com.tsg0o0.weba11y.CCWidget.fontChange")
                        }
                    }
                #endif
            }

            if fontChange {
                Section {
                    TextField("system-ui, sans-serif", text: $fontFamily)
                        .textInputAutocapitalization(.never)
                        .submitLabel(.done)
                        .accessibilityTextContentType(.sourceCode)
                        .onChange(of: fontFamily) { newValue in
                            // Remove invalid characters
                            // Note: Safari automatically handles quotes even if they are not closed
                            fontFamily = newValue.filter { char in
                                char.isLetter || char.isNumber || char.isWhitespace || char == "-" || char == "_" || char == "." || char == "," || char == "'" || char == "\""
                            }
                        }
                } footer: {
                    VStack(alignment: .leading) {
                        Text("Enter the names of fonts available in Safari.")
                        Spacer()
                        Text("Font example:")
                        Group {
                            Text("sans-serif: ABC 123 +/-")
                                .font(.system(.caption, design: .default))
                                .bold()
                                .accessibilityLabel("sans-serif")
                            Text("serif: ABC 123 +/-")
                                .font(.system(.caption, design: .serif))
                                .bold()
                                .accessibilityLabel("serif")
                            Text("monospace: ABC 123 +/-")
                                .font(.system(.caption, design: .monospaced))
                                .bold()
                                .accessibilityLabel("monospace")
                        }
                        .accessibilityTextContentType(.sourceCode)
                    }
                }
            }

            Section {
                Toggle("Disable Editing Custom Font from Shortcuts", isOn: $disableEditFontFamilyFromShortcuts)
                    .tint(.dropblue)
            }
        }
        .animation(.default, value: fontChange)
        .navigationTitle("Custom Font")
        .navigationBarTitleDisplayMode(.inline)
        #if !os(visionOS)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    } label: {
                        Label("Done", systemImage: "checkmark")
                    }
                }
            }
        #endif
    }
}
