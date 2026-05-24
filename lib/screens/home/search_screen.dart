import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import '../../controllers/item_controller.dart';
import '../item/item_detail_screen.dart';
import 'package:intl/intl.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All';

  final List<String> _filters = [
    'All',
    'Lost',
    'Found',
    'Electronics',
    'Wallet/ID',
    'Keys',
    'Books/Stationery',
    'Clothing',
    'Other'
  ];

  @override
  Widget build(BuildContext context) {
    final ItemController itemController = Get.find<ItemController>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by name, location or description...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _filters.length,
            itemBuilder: (context, index) {
              final filter = _filters[index];
              final isSelected = _selectedFilter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(filter),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) _selectedFilter = filter;
                    });
                  },
                  selectedColor: Colors.indigo.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.indigo : Colors.black87,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Obx(() {
            final filteredItems = itemController.items.where((item) {
              final matchesFilter = _selectedFilter == 'All' ||
                  item.type == _selectedFilter ||
                  item.category.toLowerCase() ==
                      _selectedFilter.toLowerCase();

              final q = _searchQuery.toLowerCase();
              final matchesSearch = q.isEmpty ||
                  item.name.toLowerCase().contains(q) ||
                  item.location.toLowerCase().contains(q) ||
                  item.description.toLowerCase().contains(q) ||
                  item.category.toLowerCase().contains(q);

              return matchesFilter && matchesSearch;
            }).toList();

            if (filteredItems.isEmpty) {
              return const Center(
                child: Text(
                  'No items match your search.',
                  style: TextStyle(color: Colors.grey),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filteredItems.length,
              itemBuilder: (context, index) {
                final item = filteredItems[index];
                final tagColor =
                    item.type == 'Lost' ? Colors.redAccent : Colors.green;
                final formattedDate =
                    DateFormat('MMM d, h:mm a').format(item.timestamp);

                return GestureDetector(
                  onTap: () => Get.to(() => ItemDetailScreen(item: item)),
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: item.imagePath.isNotEmpty &&
                                File(item.imagePath).existsSync()
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(File(item.imagePath),
                                    fit: BoxFit.cover, width: 60, height: 60))
                            : const Icon(Icons.image, color: Colors.grey),
                      ),
                      title: Text('${item.type}: ${item.name}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('📍 ${item.location}'),
                          const SizedBox(height: 4),
                          Text(item.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(formattedDate,
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.grey)),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: tagColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(item.type,
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: tagColor,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}
