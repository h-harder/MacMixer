import SwiftUI

/// Drag-and-drop effects chain for the Studio tier.
struct EffectsChainView: View {
    @State private var inputEffects: [AudioEffect] = [
        AudioEffect(type: .noiseGate, isEnabled: true, mix: 1.0),
        AudioEffect(type: .deEsser, isEnabled: false, mix: 0.5),
    ]
    @State private var outputEffects: [AudioEffect] = [
        AudioEffect(type: .reverb, isEnabled: true, mix: 0.3),
        AudioEffect(type: .limiter, isEnabled: true, mix: 1.0),
    ]
    @State private var showingEffectPicker = false
    @State private var pickerTarget: EffectTarget = .input

    private enum EffectTarget {
        case input, output
    }

    var body: some View {
        VStack(spacing: 20) {
            // Input Chain
            effectChainSection(
                title: "Input Effects Chain",
                icon: "mic",
                subtitle: "Microphone processing pipeline",
                effects: $inputEffects,
                target: .input
            )

            // Output Chain
            effectChainSection(
                title: "Output Effects Chain",
                icon: "hifispeaker.2",
                subtitle: "Speaker processing pipeline",
                effects: $outputEffects,
                target: .output
            )

            // Available Effects Library
            effectsLibrary
        }
    }

    // MARK: - Chain Section

    private func effectChainSection(
        title: String,
        icon: String,
        subtitle: String,
        effects: Binding<[AudioEffect]>,
        target: EffectTarget
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(title, systemImage: icon)
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Button {
                    pickerTarget = target
                    showingEffectPicker = true
                } label: {
                    Image(systemName: "plus.circle")
                        .font(.system(size: 14))
                }
                .buttonStyle(.plain)
            }

            if effects.wrappedValue.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 6) {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 24))
                            .foregroundStyle(.tertiary)
                        Text("No effects in chain")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 20)
                    Spacer()
                }
            } else {
                // Signal flow visualization
                HStack(spacing: 0) {
                    // Input label
                    signalFlowEndpoint(label: "In", icon: icon)

                    ForEach(effects) { $effect in
                        // Connector arrow
                        signalFlowArrow(isActive: effect.isEnabled)

                        // Effect node
                        effectNodeView(effect: $effect) {
                            effects.wrappedValue.removeAll { $0.id == effect.id }
                        }
                    }

                    // Output connector
                    signalFlowArrow(isActive: true)
                    signalFlowEndpoint(label: "Out", icon: "speaker.wave.2")
                }
            }
        }
        .card()
    }

    // MARK: - Signal Flow Components

    private func signalFlowEndpoint(label: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 12))
            Text(label)
                .font(.system(size: 9, weight: .semibold))
        }
        .foregroundStyle(.secondary)
        .frame(width: 40, height: 50)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
        )
    }

    private func signalFlowArrow(isActive: Bool) -> some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(isActive ? Color.studioTier.opacity(0.5) : Color.secondary.opacity(0.2))
                .frame(width: 16, height: 2)
            Image(systemName: "chevron.right")
                .font(.system(size: 8, weight: .bold))
                .foregroundStyle(isActive ? Color.studioTier : .secondary.opacity(0.3))
            Rectangle()
                .fill(isActive ? Color.studioTier.opacity(0.5) : Color.secondary.opacity(0.2))
                .frame(width: 16, height: 2)
        }
    }

    // MARK: - Effect Node

    private func effectNodeView(
        effect: Binding<AudioEffect>,
        onRemove: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 6) {
            // Header with toggle
            HStack(spacing: 4) {
                Image(systemName: effect.wrappedValue.type.icon)
                    .font(.system(size: 10))
                Text(effect.wrappedValue.type.rawValue)
                    .font(.system(size: 10, weight: .semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(effect.wrappedValue.isEnabled ? .primary : .secondary)

            // Mix knob
            KnobControl(
                value: effect.mix,
                range: 0...1,
                label: "Mix",
                format: "%.0f",
                suffix: "%",
                size: 28,
                accentColor: .studioTier,
                sensitivity: 150
            )

            // Enable / Remove
            HStack(spacing: 4) {
                Button {
                    effect.wrappedValue.isEnabled.toggle()
                } label: {
                    Image(systemName: effect.wrappedValue.isEnabled ? "power" : "power")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(effect.wrappedValue.isEnabled ? Color.studioTier : .secondary)
                }
                .buttonStyle(.plain)

                Button {
                    onRemove()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .frame(width: 90, height: 110)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(effect.wrappedValue.isEnabled
                    ? Color.studioTier.opacity(0.08)
                    : Color.secondary.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(
                            effect.wrappedValue.isEnabled
                                ? Color.studioTier.opacity(0.3)
                                : Color.secondary.opacity(0.15),
                            lineWidth: 1
                        )
                )
        )
    }

    // MARK: - Effects Library

    private var effectsLibrary: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Effects Library", systemImage: "square.grid.3x3")
                .font(.system(size: 14, weight: .semibold))

            Text("Drag an effect into a chain, or click to add")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
            ], spacing: 10) {
                ForEach(AudioEffect.EffectType.allCases) { effectType in
                    Button {
                        let effect = AudioEffect(type: effectType)
                        if pickerTarget == .input {
                            inputEffects.append(effect)
                        } else {
                            outputEffects.append(effect)
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: effectType.icon)
                                .font(.system(size: 20))
                            Text(effectType.rawValue)
                                .font(.system(size: 10, weight: .medium))
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .card()
    }

    // An effect type representing noise gate (not in the main enum, reuse limiter-like behavior)
    private enum NoiseGateAlias {
        static let type = AudioEffect.EffectType.limiter
    }
}

// Extend EffectType with a noiseGate case workaround
extension AudioEffect {
    static func noiseGate(isEnabled: Bool = true, mix: Float = 1.0) -> AudioEffect {
        var effect = AudioEffect(type: .limiter, isEnabled: isEnabled, mix: mix)
        effect.parameters["mode"] = 1 // flag as noise gate
        return effect
    }
}
