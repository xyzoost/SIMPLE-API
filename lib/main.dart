import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dragon Ball Characters',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Colors.transparent,
      ),
      home: const DragonBallCharactersPage(),
    );
  }
}

class DragonBallCharactersPage extends StatefulWidget {
  const DragonBallCharactersPage({super.key});

  @override
  State<DragonBallCharactersPage> createState() =>
      _DragonBallCharactersPageState();
}

class _DragonBallCharactersPageState extends State<DragonBallCharactersPage> {
  List<dynamic> characters = [];
  bool isLoading = false;
  String? error;
  int currentPage = 1;
  bool hasMore = true;

  Future<void> fetchDragonBallCharacters({bool loadMore = false}) async {
    if (!loadMore) {
      setState(() {
        isLoading = true;
        error = null;
      });
    }

    final url = Uri.parse(
      'https://dragonball-api.com/api/characters?page=$currentPage&limit=20',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['items'] == null || jsonData['items'].isEmpty) {
          setState(() {
            hasMore = false;
          });
          return;
        }

        if (loadMore) {
          setState(() {
            characters.addAll(jsonData['items']);
          });
        } else {
          setState(() {
            characters = jsonData['items'];
          });
        }

        // Check if there are more pages
        if (jsonData['items'].length < 20) {
          setState(() {
            hasMore = false;
          });
        } else {
          setState(() {
            currentPage++;
          });
        }
      } else {
        throw Exception('Failed to load data: HTTP ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> loadMoreCharacters() async {
    if (isLoading || !hasMore) return;
    await fetchDragonBallCharacters(loadMore: true);
  }

  @override
  void initState() {
    super.initState();
    fetchDragonBallCharacters();
  }

  Color _getKiColor(int ki) {
    if (ki < 1000) return Colors.blue[300]!;
    if (ki < 5000) return Colors.green[300]!;
    if (ki < 10000) return Colors.orange[300]!;
    return Colors.red[300]!;
  }

  String _formatKi(int ki) {
    if (ki >= 1000000) {
      return '${(ki / 1000000).toStringAsFixed(1)}M';
    } else if (ki >= 1000) {
      return '${(ki / 1000).toStringAsFixed(1)}K';
    }
    return ki.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Dragon Ball Characters',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange[800]!, Colors.orange[400]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              setState(() {
                currentPage = 1;
                hasMore = true;
              });
              fetchDragonBallCharacters();
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.orange[100]!, Colors.orange[50]!],
          ),
        ),
        child: isLoading && characters.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.orange[800]!,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Loading Dragon Ball Characters...',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              )
            : error != null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error: $error',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          currentPage = 1;
                          hasMore = true;
                        });
                        fetchDragonBallCharacters();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange[800],
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                      child: const Text(
                        'Retry',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              )
            : characters.isEmpty
            ? const Center(
                child: Text(
                  'No characters available',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
              )
            : RefreshIndicator(
                onRefresh: () {
                  setState(() {
                    currentPage = 1;
                    hasMore = true;
                  });
                  return fetchDragonBallCharacters();
                },
                color: Colors.orange[800],
                child: NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (scrollInfo is ScrollEndNotification &&
                        scrollInfo.metrics.pixels ==
                            scrollInfo.metrics.maxScrollExtent &&
                        hasMore) {
                      loadMoreCharacters();
                    }
                    return false;
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 80, bottom: 20),
                    itemCount: characters.length + (hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == characters.length) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: hasMore
                                ? CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.orange[800]!,
                                    ),
                                  )
                                : const Text(
                                    'No more characters to load',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                          ),
                        );
                      }

                      final character = characters[index];
                      final name = character['name'] ?? 'Unknown';
                      final ki = character['ki'] ?? 'Unknown';
                      final maxKi = character['maxKi'] ?? 'Unknown';
                      final race = character['race'] ?? 'Unknown';
                      final gender = character['gender'] ?? 'Unknown';
                      final description =
                          character['description'] ?? 'No description';
                      final image = character['image'] ?? '';

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 4.0,
                        ),
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: image.isNotEmpty
                                ? CircleAvatar(
                                    backgroundImage: NetworkImage(image),
                                    radius: 24,
                                  )
                                : CircleAvatar(
                                    backgroundColor: Colors.orange[200],
                                    radius: 24,
                                    child: const Icon(
                                      Icons.person,
                                      color: Colors.white,
                                    ),
                                  ),
                            title: Text(
                              name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$race • $gender',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                if (ki != 'Unknown' && ki is int && ki > 0)
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getKiColor(ki),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'KI: ${_formatKi(ki)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: Text(name),
                                    content: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (image.isNotEmpty)
                                            Center(
                                              child: Image.network(
                                                image,
                                                height: 150,
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                          const SizedBox(height: 16),
                                          Text(
                                            'Race: $race',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text('Gender: $gender'),
                                          if (ki != 'Unknown' && ki is int)
                                            Text('KI: ${_formatKi(ki)}'),
                                          if (maxKi != 'Unknown' &&
                                              maxKi is int &&
                                              maxKi > 0)
                                            Text('Max KI: ${_formatKi(maxKi)}'),
                                          const SizedBox(height: 16),
                                          const Text(
                                            'Description:',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(description),
                                        ],
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        child: const Text('Close'),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
      ),
    );
  }
}
