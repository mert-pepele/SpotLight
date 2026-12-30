import 'package:flutter/material.dart';

import '../../models/program_models.dart';
import '../../services/program_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/program_dialogs.dart';
import '../../widgets/state_views.dart';

/// S22 — Mekan yönetimi (FR-PROG-01).
class VenueManagementScreen extends StatefulWidget {
  const VenueManagementScreen({super.key});

  @override
  State<VenueManagementScreen> createState() => _VenueManagementScreenState();
}

class _VenueManagementScreenState extends State<VenueManagementScreen> {
  late final ProgramService _service = ProgramService();
  List<Venue> _venues = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final items = await _service.getVenues();
      if (!mounted) return;
      setState(() {
        _venues = items;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Mekanlar yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _edit({Venue? venue}) async {
    final result = await showVenueEditorDialog(context, venue: venue);
    if (result == null || !mounted) return;
    try {
      await _service.saveVenue(result);
      if (!mounted) return;
      _showMessage(venue == null ? 'Mekan eklendi.' : 'Mekan güncellendi.');
      await _load();
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Mekan kaydedilemedi: $error');
    }
  }

  Future<void> _delete(Venue venue) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Mekan silinsin mi?',
      message: '"${venue.name}" silinecek.',
      confirmLabel: 'Sil',
    );
    if (!confirmed || !mounted) return;
    try {
      await _service.deleteVenue(venue);
      if (!mounted) return;
      _showMessage('Mekan silindi.');
      await _load();
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage(error.toString());
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mekan Yönetimi'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: const Text('Yeni mekan'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _load);
    }
    if (_venues.isEmpty) {
      return EmptyView(
        icon: Icons.location_on_outlined,
        message: 'Henüz mekan yok. Gösterim planlamak için bir salon ekle.',
        actionLabel: 'Yeni mekan',
        onAction: () => _edit(),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
        itemCount: _venues.length,
        itemBuilder: (context, index) {
          final venue = _venues[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(venue.name),
              subtitle: Text('${venue.address}\nKapasite: ${venue.capacity}'),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(
                tooltip: 'İşlemler',
                onSelected: (value) {
                  if (value == 'edit') {
                    _edit(venue: venue);
                  } else {
                    _delete(venue);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Düzenle')),
                  PopupMenuItem(value: 'delete', child: Text('Sil')),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}