import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:verger/blocs/authentication/authentication_bloc.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/views/add_orchard/add_orchard.dart';
import 'package:verger/ui/views/home/widgets/orchard_card.dart';

class OrchardList extends StatefulWidget {
  const OrchardList({super.key});

  @override
  State<OrchardList> createState() => _OrchardListState();
}

class _OrchardListState extends State<OrchardList> {
  // Controller to handle input text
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
    final orchardRepo = Provider.of<OrchardRepository>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Mes vergers", style: titleStyle(context)),
        actions: [
          IconButton(
            onPressed: () {
              context.read<AuthenticationBloc>().add(
                AuthenticationSignOutEvent(),
              );
            },
            icon: Icon(Icons.logout, color: Color(0xFF3F7D58)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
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
                      decoration: fieldStyle("Rechercher un verger..."),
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

            const Divider(color: Color(0xFFB3B3B3), height: 28),

            Expanded(
              child: StreamBuilder<List<OrchardData>>(
                stream: orchardRepo.watchOrchards(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text("Erreur: ${snapshot.error}"));
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text("Aucun verger pour le moment"),
                    );
                  }

                  final allOrchards = snapshot.data!;

                  final filteredOrchards = _searchQuery.isEmpty
                      ? allOrchards
                      : allOrchards.where((o) {
                          final name = o.name.toLowerCase();
                          return name.contains(_searchQuery);
                        }).toList();

                  if (filteredOrchards.isEmpty) {
                    return const Center(child: Text("Aucun résultat trouvé"));
                  }

                  return Scrollbar(
                    radius: const Radius.circular(20),
                    thickness: 8,
                    child: ListView.separated(
                      itemCount: filteredOrchards.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final orchard = filteredOrchards[index];
                        return OrchardCard(data: orchard);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => const AddOrchard()));
        },
        child: const Icon(Icons.add_rounded, size: 50),
      ),
    );
  }
}
