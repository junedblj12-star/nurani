import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/core/location/location_service.dart';
import 'package:nurani/features/prayer/presentation/prayer_providers.dart';

/// Lembar pemilih lokasi (S-01): tombol GPS manual dengan penjelasan privasi
/// serta daftar kota/kabupaten Indonesia offline (`assets/data/cities.json`).
Future<void> showLocationPickerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => const _LocationPickerSheet(),
  );
}

class _LocationPickerSheet extends ConsumerStatefulWidget {
  const _LocationPickerSheet();

  @override
  ConsumerState<_LocationPickerSheet> createState() =>
      _LocationPickerSheetState();
}

class _LocationPickerSheetState extends ConsumerState<_LocationPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _statusMessage;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleGpsUpdate() async {
    final l10n = context.l10n;
    setState(() => _statusMessage = null);

    final result = await ref
        .read(activeLocationControllerProvider.notifier)
        .refreshFromGps();
    if (!mounted) return;

    switch (result.status) {
      case LocationFetchStatus.success:
        final cityName = result.location?.name ?? '';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.locationUpdatedSnackbar(cityName))),
        );
        Navigator.of(context).pop();
      case LocationFetchStatus.permissionDenied:
      case LocationFetchStatus.permissionPermanentlyDenied:
        setState(() => _statusMessage = l10n.locationDeniedMessage);
      case LocationFetchStatus.serviceDisabled:
        setState(() => _statusMessage = l10n.locationDisabledMessage);
      case LocationFetchStatus.error:
        setState(() => _statusMessage = l10n.locationErrorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final locState = ref.watch(activeLocationControllerProvider);
    final citiesAsync = ref.watch(indonesianCitiesProvider);

    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.85,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.chooseCityManualAction,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.locationRationaleMessage,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: locState.isUpdating ? null : _handleGpsUpdate,
                    icon: locState.isUpdating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location),
                    label: Text(l10n.useGpsLocationAction),
                  ),
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _statusMessage!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value.trim()),
                    decoration: InputDecoration(
                      hintText: l10n.searchCityHint,
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.45),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: citiesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(child: Text(l10n.loadErrorMessage)),
                data: (cities) {
                  final lower = _query.toLowerCase();
                  final filtered = lower.isEmpty
                      ? cities
                      : cities
                          .where(
                            (c) =>
                                c.name.toLowerCase().contains(lower) ||
                                c.province.toLowerCase().contains(lower),
                          )
                          .toList(growable: false);

                  return ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, indent: 16),
                    itemBuilder: (context, index) {
                      final city = filtered[index];
                      final isSelected =
                          !locState.location.isFromGps &&
                          locState.location.cityId == city.id;
                      return ListTile(
                        minTileHeight: 56,
                        title: Text(city.name),
                        subtitle: Text('${city.province} · ${city.tzLabel}'),
                        trailing: isSelected
                            ? Icon(Icons.check_circle, color: colorScheme.primary)
                            : null,
                        onTap: () async {
                          await ref
                              .read(activeLocationControllerProvider.notifier)
                              .selectCity(city);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n.locationUpdatedSnackbar(city.name),
                              ),
                            ),
                          );
                          Navigator.of(context).pop();
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
