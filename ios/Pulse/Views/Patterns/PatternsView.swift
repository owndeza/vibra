import SwiftUI

struct PatternsView: View {
    @EnvironmentObject private var model: AppModel
    @State private var editingPattern: CustomPattern?
    @State private var creatingPattern = false

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 14)]
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(PatternKind.allCases.filter { $0 != .custom }) { pattern in
                        PatternCard(pattern: pattern, selected: model.simulation.pattern == pattern) { model.selectPattern(pattern) }
                    }
                }
                .padding(.horizontal, 20)
                if !model.store.customPatterns.isEmpty {
                    HStack { Text("Custom signals").font(.title2.bold()); Spacer() }.padding(.horizontal, 20).padding(.top, 12)
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(model.store.customPatterns) { pattern in
                            CustomPatternCard(pattern: pattern, onSelect: { model.selectPattern(.custom) }, onEdit: { editingPattern = pattern }, onDelete: { model.store.deletePattern(pattern) })
                        }
                    }.padding(.horizontal, 20)
                }
            }
            .navigationTitle("Patterns")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { creatingPattern = true } label: { Label("New pattern", systemImage: "plus") }
                }
            }
            .sheet(isPresented: $creatingPattern) { PatternEditor(pattern: nil) }
            .sheet(item: $editingPattern) { PatternEditor(pattern: $0) }
        }
    }
}

private struct PatternCard: View {
    let pattern: PatternKind; let selected: Bool; let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 14) {
                HStack { Image(systemName: pattern.symbol).foregroundStyle(selected ? Color(hex: 0x48E5FF) : .white.opacity(0.6)); Spacer(); if selected { Image(systemName: "checkmark.circle.fill").foregroundStyle(Color(hex: 0x8B5CF6)) } }
                WaveformView(pattern: pattern, active: true, samples: 40).frame(height: 50)
                Text(pattern.title).font(.headline)
            }.padding(16).frame(maxWidth: .infinity, alignment: .leading).glassPanel(cornerRadius: 20)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(selected ? Color(hex: 0x8B5CF6).opacity(0.8) : .clear, lineWidth: 1.5))
        }.buttonStyle(.plain)
    }
}

private struct CustomPatternCard: View {
    let pattern: CustomPattern; let onSelect: () -> Void; let onEdit: () -> Void; let onDelete: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CustomWaveform(points: pattern.points).frame(height: 60)
            HStack {
                Text(pattern.name).font(.headline).lineLimit(1)
                Spacer()
                Menu { Button("Use", action: onSelect); Button("Edit", action: onEdit); Button("Delete", role: .destructive, action: onDelete) } label: { Image(systemName: "ellipsis.circle") }
            }
        }.padding(16).glassPanel(cornerRadius: 20)
    }
}

struct CustomWaveform: View {
    let points: [Double]
    var body: some View {
        Canvas { context, size in
            guard points.count > 1 else { return }
            var path = Path()
            for (index, point) in points.enumerated() {
                let p = CGPoint(x: size.width * Double(index) / Double(points.count - 1), y: size.height * (1 - point))
                index == 0 ? path.move(to: p) : path.addLine(to: p)
            }
            context.addFilter(.shadow(color: Color(hex: 0x48E5FF).opacity(0.7), radius: 5))
            context.stroke(path, with: .linearGradient(Gradient(colors: [Color(hex: 0x8B5CF6), Color(hex: 0x48E5FF)]), startPoint: .zero, endPoint: CGPoint(x: size.width, y: 0)), lineWidth: 2)
        }
    }
}

private struct PatternEditor: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var draft: CustomPattern

    init(pattern: CustomPattern?) { _draft = State(initialValue: pattern ?? CustomPattern(name: "New signal", points: [0.2, 0.7, 0.35, 0.9, 0.45, 0.15, 0.6, 0.25])) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                CustomWaveform(points: draft.points).frame(height: 120).padding().glassPanel()
                TextField("Pattern name", text: $draft.name).textFieldStyle(.roundedBorder)
                VStack(spacing: 14) {
                    ForEach(draft.points.indices, id: \.self) { index in
                        HStack { Text("\(index + 1)").font(.caption.monospacedDigit()).foregroundStyle(.secondary).frame(width: 20); Slider(value: $draft.points[index], in: 0...1).tint(index.isMultiple(of: 2) ? Color(hex: 0x8B5CF6) : Color(hex: 0x48E5FF)) }
                    }
                }
                Spacer()
            }.padding(20).navigationTitle("Shape signal").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) { Button("Save") { draft.updatedAt = Date(); model.store.upsert(draft); dismiss() }.disabled(draft.name.trimmingCharacters(in: .whitespaces).isEmpty) }
                }
        }.presentationDetents([.large])
    }
}

