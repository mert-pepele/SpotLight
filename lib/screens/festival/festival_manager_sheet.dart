import 'package:flutter/material.dart';

import '../../models/festival_models.dart';
import '../../services/festival_service.dart';
import '../../services/session_service.dart';
import '../../widgets/festival_dialogs.dart';
import '../../widgets/state_views.dart';

/// S08 içinde admin için festival listesi ve düzenleme paneli (FR-FEST-01).
Future<void> showFestivalManagerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const FestivalManagerSheet(),
  );
}

class FestivalManagerSheet extends StatefulWidget {
  const FestivalManagerSheet({super.key});

  @override
  State<FestivalManagerSheet> createState() => _FestivalManagerSheetState();
}

class _FestivalManagerSheetState extends State<FestivalManagerSheet> {
  late final FestivalService _service = FestivalService();
  List<Festival> _festivals = [];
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
      final items = await _service.getFestivals();
      if (!mounted) return;
      setState(() {
        _festivals = items;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Festivaller yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _edit({Festival? festival}) async {
    final result = await showFestivalEditorDialog(
      context,
      festival: festival,
      createdBy: SessionService.instance.user?.id ?? '',
    );
    if (result == null || !mounted) return;
    try {
      await _service.saveFestival(result);
      await _load();
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Festival kaydedilemedi: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text('Festivaller', style: theme.textTheme.titleLarge),
                ),
                FilledButton.icon(
                  onPressed: () => _edit(),
                  icon: const Icon(Icons.add),
                  label: const Text('Yeni festival'),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _load);
    }
    if (_festivals.isEmpty) {
      return const EmptyView(
        icon: Icons.business_outlined,
        message: 'Henüz festival yok. Yeni bir festival ekleyebilirsin.',
      );
    }
    return ListView.builder(
      itemCount: _festivals.length,
      itemBuilder: (context, index) {
        final festival = _festivals[index];
        return ListTile(
          leading: const Icon(Icons.business_outlined),
          title: Text(festival.name),
          subtitle: Text(festival.city),
          trailing: IconButton(
            tooltip: 'Düzenle',
            onPressed: () => _edit(festival: festival),
            icon: const Icon(Icons.edit_outlined),
          ),
        );
      },
    );
  }
}