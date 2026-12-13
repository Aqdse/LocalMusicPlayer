import 'package:material_ui/material_ui.dart';

import '../domain/media_library.dart';
import '../domain/media_library_models.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.mediaLibrary,
    this.onTrackSelected,
  });

  final MediaLibrary? mediaLibrary;
  final Future<void> Function(MediaLibraryTrack track)? onTrackSelected;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  static const int _pageSize = 50;

  final TextEditingController _searchController = TextEditingController();
  List<MediaLibraryTrack> _tracks = const [];
  int _totalCount = 0;
  int _offset = 0;
  bool _isLoading = true;
  String? _error;
  String? _openingTrackId;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _loadTracks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTracks({int? offset}) async {
    final library = widget.mediaLibrary;
    if (library == null) {
      setState(() {
        _isLoading = false;
        _error = 'Media Library недоступна.';
      });
      return;
    }

    final requestedOffset = offset ?? _offset;
    final generation = ++_loadGeneration;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final page = await library.getTracks(
        MediaLibraryTrackQuery(
          searchText: _searchController.text.trim().isEmpty
              ? null
              : _searchController.text.trim(),
          status: MediaLibraryTrackStatus.active,
          sortField: MediaLibraryTrackSortField.title,
          pageSize: _pageSize,
          offset: requestedOffset,
        ),
      );
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _tracks = page.tracks;
        _totalCount = page.totalCount;
        _offset = requestedOffset;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _isLoading = false;
        _error = 'Не удалось загрузить Library: $error';
      });
    }
  }

  Future<void> _openTrack(MediaLibraryTrack track) async {
    final callback = widget.onTrackSelected;
    if (callback == null || _openingTrackId != null) return;

    setState(() => _openingTrackId = track.trackId);
    try {
      await callback(track);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось открыть трек: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _openingTrackId = null);
      }
    }
  }

  String _titleOf(MediaLibraryTrack track) {
    final title = track.title?.trim();
    return title == null || title.isEmpty ? 'Без названия' : title;
  }

  @override
  Widget build(BuildContext context) {
    final firstNumber = _totalCount == 0 ? 0 : _offset + 1;
    final lastNumber = (_offset + _tracks.length).clamp(0, _totalCount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: [
          IconButton(
            tooltip: 'Обновить',
            onPressed: _isLoading ? null : () => _loadTracks(offset: 0),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _loadTracks(offset: 0),
              decoration: InputDecoration(
                labelText: 'Поиск по названию',
                hintText: 'Введите название трека',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Очистить поиск',
                  onPressed: _searchController.text.isEmpty
                      ? null
                      : () {
                          _searchController.clear();
                          _loadTracks(offset: 0);
                        },
                  icon: const Icon(Icons.clear),
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text('Треков: $_totalCount'),
                const Spacer(),
                if (_totalCount > 0)
                  Text('$firstNumber–$lastNumber из $_totalCount'),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_error!, textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () => _loadTracks(),
                                child: const Text('Повторить'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _tracks.isEmpty
                        ? const Center(
                            child: Text('В Library пока нет треков.'),
                          )
                        : ListView.separated(
                            itemCount: _tracks.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final track = _tracks[index];
                              final details = <String>[
                                if (track.year != null) track.year.toString(),
                                if (track.genre != null &&
                                    track.genre!.trim().isNotEmpty)
                                  track.genre!,
                              ];
                              return ListTile(
                                leading: const Icon(Icons.music_note),
                                title: Text(_titleOf(track)),
                                subtitle: details.isEmpty
                                    ? null
                                    : Text(details.join(' • ')),
                                onTap: widget.onTrackSelected == null ||
                                        _openingTrackId != null
                                    ? null
                                    : () => _openTrack(track),
                                trailing: _openingTrackId == track.trackId
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : null,
                              );
                            },
                          ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Предыдущая страница',
                  onPressed: _isLoading || _offset == 0
                      ? null
                      : () => _loadTracks(
                            offset: (_offset - _pageSize).clamp(0, _totalCount),
                          ),
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  tooltip: 'Следующая страница',
                  onPressed: _isLoading || _offset + _tracks.length >= _totalCount
                      ? null
                      : () => _loadTracks(offset: _offset + _pageSize),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
