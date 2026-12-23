import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/seat_finder.dart';
import '../../domain/tier.dart';

/// Immutable UI filter and ghost-preview state for the seat map.
@immutable
final class MapFilterState {
  const MapFilterState({
    this.highlightedTier,
    this.accessibleOnly = false,
    this.previewSuggestions = const [],
    this.activePreviewIndex = 0,
    this.previewLabel,
  });

  final Tier? highlightedTier;
  final bool accessibleOnly;
  final List<SeatSuggestion> previewSuggestions;
  final int activePreviewIndex;
  final String? previewLabel;

  SeatSuggestion? get activeSuggestion {
    if (previewSuggestions.isEmpty) return null;
    final idx = activePreviewIndex.clamp(0, previewSuggestions.length - 1);
    return previewSuggestions[idx];
  }

  MapFilterState copyWith({
    Tier? Function()? highlightedTier,
    bool? accessibleOnly,
    List<SeatSuggestion>? previewSuggestions,
    int? activePreviewIndex,
    String? Function()? previewLabel,
  }) => MapFilterState(
    highlightedTier: highlightedTier != null
        ? highlightedTier()
        : this.highlightedTier,
    accessibleOnly: accessibleOnly ?? this.accessibleOnly,
    previewSuggestions: previewSuggestions ?? this.previewSuggestions,
    activePreviewIndex: activePreviewIndex ?? this.activePreviewIndex,
    previewLabel: previewLabel != null ? previewLabel() : this.previewLabel,
  );
}

final class MapFilterNotifier extends Notifier<MapFilterState> {
  @override
  MapFilterState build() => const MapFilterState();

  void toggleTier(Tier tier) {
    final next = state.highlightedTier == tier ? null : tier;
    state = state.copyWith(highlightedTier: () => next);
  }

  void toggleAccessible() {
    state = state.copyWith(accessibleOnly: !state.accessibleOnly);
  }

  void clearFilters() {
    state = state.copyWith(
      highlightedTier: () => null,
      accessibleOnly: false,
    );
  }

  void showPreview(List<SeatSuggestion> suggestions, String label) {
    state = state.copyWith(
      previewSuggestions: List.unmodifiable(suggestions),
      activePreviewIndex: 0,
      previewLabel: () => label,
    );
  }

  void nextPreview() {
    if (state.previewSuggestions.length <= 1) return;
    final next = (state.activePreviewIndex + 1) % state.previewSuggestions.length;
    state = state.copyWith(activePreviewIndex: next);
  }

  void clearPreview() {
    state = state.copyWith(
      previewSuggestions: const [],
      activePreviewIndex: 0,
      previewLabel: () => null,
    );
  }
}

final mapFilterProvider = NotifierProvider<MapFilterNotifier, MapFilterState>(
  MapFilterNotifier.new,
);
