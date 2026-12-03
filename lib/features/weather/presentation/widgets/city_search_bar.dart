import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/debouncer.dart';
import '../../domain/entities/geo_location.dart';

/// Interactive search bar with debounced suggestions popup and GPS button.
class CitySearchBar extends StatefulWidget {
  final List<GeoLocation> suggestions;
  final bool isSearching;
  final ValueChanged<String> onChanged;
  final ValueChanged<GeoLocation> onSelectLocation;
  final VoidCallback onUseCurrentLocation;

  const CitySearchBar({
    super.key,
    required this.suggestions,
    required this.isSearching,
    required this.onChanged,
    required this.onSelectLocation,
    required this.onUseCurrentLocation,
  });

  @override
  State<CitySearchBar> createState() => _CitySearchBarState();
}

class _CitySearchBarState extends State<CitySearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final Debouncer _debouncer = Debouncer(
    delay: const Duration(milliseconds: AppConstants.debounceDurationMs),
  );

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              const Icon(Icons.search, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  style: const TextStyle(color: Colors.white),
                  cursorColor: Colors.white,
                  decoration: const InputDecoration(
                    hintText: 'Search city...',
                    hintStyle: TextStyle(color: Colors.white60),
                    border: InputBorder.none,
                  ),
                  onChanged: (query) {
                    _debouncer.run(() {
                      widget.onChanged(query);
                    });
                  },
                ),
              ),
              if (widget.isSearching)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                ),
              if (_controller.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white),
                  onPressed: () {
                    _controller.clear();
                    widget.onChanged('');
                  },
                ),
              IconButton(
                icon: const Icon(Icons.my_location, color: Colors.white),
                tooltip: 'Use current location',
                onPressed: () {
                  _focusNode.unfocus();
                  widget.onUseCurrentLocation();
                },
              ),
            ],
          ),
        ),
        if (widget.suggestions.isNotEmpty && _focusNode.hasFocus)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 10,
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: widget.suggestions.length,
              separatorBuilder: (context, index) => const Divider(height: 1, color: Colors.white12),
              itemBuilder: (context, index) {
                final location = widget.suggestions[index];
                return ListTile(
                  leading: const Icon(Icons.location_on_outlined, color: Colors.white70),
                  title: Text(
                    location.name,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    location.displayName,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  onTap: () {
                    _controller.text = location.name;
                    _focusNode.unfocus();
                    widget.onSelectLocation(location);
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}
