import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_apis/data/model/anime_response.dart';
import 'package:flutter_apis/data/repository.dart';

// Colores constantes para mantener consistencia
class AppColors {
  static const Color darkBackground = Color(0xFF1b1b1b);
  static const Color darkCard = Color(0xFF333333);
  static const Color darkSubtitle = Color(0xFF2c2c2c);
  static const Color statusFinished = Color(0xFFb11c1c);
  static const Color statusOngoing = Color(0xFF22c55e);
  static const Color textPrimary = Colors.white;
}

// Estilos reutilizables
class AppTextStyles {
  static const TextStyle titleStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle categoryStyle = TextStyle(
    fontSize: 16,
    color: AppColors.textPrimary,
  );

  static const TextStyle descriptionStyle = TextStyle(
    fontSize: 15,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const TextStyle ratingStyle = TextStyle(
    fontSize: 50,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle statusStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
}

// Widget para el estado del anime
class AnimeStatusBadge extends StatelessWidget {
  final String status;

  const AnimeStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final isFinished = status == 'Finalizado';
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
      decoration: BoxDecoration(
        color: isFinished ? AppColors.statusFinished : AppColors.statusOngoing,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(status.toUpperCase(), style: AppTextStyles.statusStyle),
    );
  }
}

// Widget para la imagen con badge
class AnimeImageContainer extends StatelessWidget {
  final String? imageUrl;
  final String status;

  const AnimeImageContainer({
    super.key,
    required this.imageUrl,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (imageUrl != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              imageUrl!,
              width: double.infinity,
              height: 300,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: double.infinity,
                  height: 300,
                  color: AppColors.darkSubtitle,
                  child: const Center(
                    child: Icon(Icons.broken_image, color: Colors.grey),
                  ),
                );
              },
            ),
          ),
        AnimeStatusBadge(status: status),
      ],
    );
  }
}

// Widget para la información del anime
class AnimeInfoSection extends StatelessWidget {
  final String? name;
  final List<String>? categories;
  final String? description;
  final int? rating;

  const AnimeInfoSection({
    super.key,
    required this.name,
    required this.categories,
    required this.description,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (name != null) Text(name!, style: AppTextStyles.titleStyle),
          const SizedBox(height: 10),
          if (categories != null && categories!.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.darkSubtitle,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                categories!.join(', '),
                style: AppTextStyles.categoryStyle,
              ),
            ),
          const SizedBox(height: 20),
          if (description != null)
            Text(
              description!,
              textAlign: TextAlign.justify,
              style: AppTextStyles.descriptionStyle,
            ),
          const SizedBox(height: 20),
          if (rating != null)
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: AppColors.darkSubtitle,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text('⭐$rating/10', style: AppTextStyles.ratingStyle),
              ),
            ),
        ],
      ),
    );
  }
}

// Widget principal del detalle del anime
class AnimeDetailCard extends StatelessWidget {
  final AnimeResponse anime;

  const AnimeDetailCard({super.key, required this.anime});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1024;

    if (isMobile) {
      // Layout vertical para móviles y tablets
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: AnimeImageContainer(
              imageUrl: anime.image,
              status: anime.status ?? 'Desconocido',
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: AnimeInfoSection(
                name: anime.name,
                categories: anime.category,
                description: anime.description,
                rating: anime.value,
              ),
            ),
          ),
        ],
      );
    } else {
      // Layout horizontal para desktop
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              // Lado izquierdo - Imagen
              Flexible(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: AnimeImageContainer(
                    imageUrl: anime.image,
                    status: anime.status ?? 'Desconocido',
                  ),
                ),
              ),
              // Lado derecho - Información
              Flexible(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: AnimeInfoSection(
                    name: anime.name,
                    categories: anime.category,
                    description: anime.description,
                    rating: anime.value,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
}

// Pantalla principal del detalle del anime
class AnimeDetailScreen extends StatefulWidget {
  final int animeId;

  const AnimeDetailScreen({super.key, required this.animeId});

  @override
  State<AnimeDetailScreen> createState() => _AnimeDetailScreenState();
}

class _AnimeDetailScreenState extends State<AnimeDetailScreen> {
  late Future<AnimeResponse?> _animeDetailFuture;
  final Repository _repository = Repository();
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAnimeDetail();
  }

  void _loadAnimeDetail() {
    if (widget.animeId > 0) {
      setState(() {
        _animeDetailFuture = _repository.getListAnime(widget.animeId);
        _error = null;
      });
    } else {
      setState(() {
        _error = 'ID de anime inválido';
      });
    }
  }

  void _handleBack() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: _handleBack,
        ),
        elevation: 0,
      ),
      body: _error != null
          ? Center(
              child: Text(
                _error!,
                style: const TextStyle(color: Colors.red, fontSize: 18),
              ),
            )
          : FutureBuilder<AnimeResponse?>(
              future: _animeDetailFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.blueAccent),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                  );
                } else if (snapshot.hasData && snapshot.data != null) {
                  return AnimeDetailCard(anime: snapshot.data!);
                } else {
                  return const Center(
                    child: Text(
                      'Anime no encontrado',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                      ),
                    ),
                  );
                }
              },
            ),
    );
  }
}

// Pantalla de búsqueda
class AnimeSearch extends StatefulWidget {
  const AnimeSearch({super.key});

  @override
  State<AnimeSearch> createState() => _AnimeSearchState();
}

class _AnimeSearchState extends State<AnimeSearch> {
  final Repository _repository = Repository();
  Future<AnimeResponse?>? _animeInfo;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _searchAnime(String query) {
    if (query.isEmpty) {
      setState(() {
        _animeInfo = null;
      });
      return;
    }

    final id = int.tryParse(query);
    if (id != null && id > 0) {
      setState(() {
        _animeInfo = _repository.getListAnime(id);
      });
    } else {
      setState(() {
        _animeInfo = null;
      });
    }
  }

  void _navigateToDetail(AnimeResponse anime) {
    if (anime.id != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AnimeDetailScreen(animeId: anime.id!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: const Text(
          'Anime Search',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: AppColors.textPrimary),
              cursorColor: Colors.blueAccent,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Search for anime by number',
                labelStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.blueAccent),
                ),
                filled: true,
                fillColor: AppColors.darkCard,
              ),
              onChanged: _searchAnime,
            ),
          ),
          if (_animeInfo != null)
            Expanded(
              child: FutureBuilder<AnimeResponse?>(
                future: _animeInfo,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Colors.blueAccent,
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                      ),
                    );
                  } else if (snapshot.hasData && snapshot.data != null) {
                    return GestureDetector(
                      onTap: () => _navigateToDetail(snapshot.data!),
                      child: AnimeDetailCard(anime: snapshot.data!),
                    );
                  } else {
                    return const Center(
                      child: Text(
                        'No anime data found',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                        ),
                      ),
                    );
                  }
                },
              ),
            )
          else
            const Expanded(
              child: Center(
                child: Text(
                  'Search for an anime to get started',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ),
            ),
        ],
      ),
    );
  }
}