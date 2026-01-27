import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/repositories/fruits_repository.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/views/home/widgets/fruit_card.dart';

class FruitsList extends StatefulWidget {
  const FruitsList({super.key});

  @override
  State<FruitsList> createState() => _FruitsListState();
}

class _FruitsListState extends State<FruitsList> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch() {
    setState(() {
      _searchQuery = _searchController.text.trim().toLowerCase();
    });
  }

  @override
  Widget build(BuildContext context) {
    final fruitsRepo = Provider.of<FruitsRepository>(context);
    return Scaffold(
      appBar: AppBar(title: Text("Mes fiches", style: titleStyle(context))),
      body: Padding(
        padding: EdgeInsetsGeometry.all(8),
        child: Flex(
          direction: Axis.vertical,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Expanded(
                    flex: 4,
                    child: TextField(
                      controller: _searchController,
                      textAlignVertical: TextAlignVertical.center,
                      decoration: fieldStyle("Rechercher un fruit..."),
                      onSubmitted: (_) => _performSearch(),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: _performSearch,
                      child: const Text("Rechercher"),
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: Color(0xFFB3B3B3), height: 28),
            Flexible(
              child: StreamBuilder<List<Fruit>>(
                stream: fruitsRepo.watchFruit(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData) {
                    return Center(child: Text("Aucune donnée trouvée"));
                  }
                  final fruits = snapshot.data;

                  if (fruits!.isEmpty) {
                    return Center(child: Text("Aucune fiche pour le moment"));
                  }
                  final filteredFruits = _searchQuery.isEmpty
                      ? fruits
                      : fruits.where((o) {
                          final name = o.name.toLowerCase();
                          return name.contains(_searchQuery);
                        }).toList();
                  filteredFruits.sort((a, b) => a.type.compareTo(b.type));
                  // 5. No Search Results State
                  if (filteredFruits.isEmpty) {
                    return const Center(child: Text("Aucun résultat trouvé"));
                  }
                  return Scrollbar(
                    radius: const Radius.circular(20),
                    thickness: 8,
                    child: ListView.separated(
                      itemCount: filteredFruits.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final fruit = filteredFruits[index];
                        return FruitCard(fruit: fruit);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {},
      //   child: Icon(Icons.add_rounded, size: 50),
      // ),
    );
  }
}
