import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/character.dart';
import '../bloc/character_bloc.dart';
import '../bloc/character_event.dart';
import '../bloc/character_state.dart';
import '../../../conversation/presentation/pages/chat_page.dart';

class CharacterSelectionPage extends StatefulWidget {
  final String childId;

  const CharacterSelectionPage({super.key, required this.childId});

  // Mock data for demo/fallback
  static const List<Character> mockCharacters = [
    Character(
      id: "sparky_001",
      name: "Sparky",
      description: "A friendly robot who loves space and science.",
      personaPrompt: "...",
      greetingMessage: "Beep boop! I'm Sparky! Want to explore the stars?",
      avatarUrl: "https://api.dicebear.com/7.x/bottts/svg?seed=sparky",
      ageBandMin: 6,
      ageBandMax: 10,
      baseEnergyLevel: 8,
      specializedInterests: ["space", "robots"],
      preferredSkills: ["causal_reasoning"],
    ),
    Character(
      id: "luna_001",
      name: "Luna",
      description: "A magical cat who knows everything about nature.",
      personaPrompt: "...",
      greetingMessage:
          "Meow! I'm Luna. What beautiful things shall we find today?",
      avatarUrl: "https://api.dicebear.com/7.x/adventurer/svg?seed=luna",
      ageBandMin: 6,
      ageBandMax: 10,
      baseEnergyLevel: 6,
      specializedInterests: ["animals", "forests"],
      preferredSkills: ["prediction"],
    ),
    Character(
      id: "dexter_001",
      name: "Dexter",
      description: "A brave explorer who loves solving mysteries.",
      personaPrompt: "...",
      greetingMessage: "Aha! A new mystery! I'm Dexter, ready for action!",
      avatarUrl: "https://api.dicebear.com/7.x/avataaars/svg?seed=dexter",
      ageBandMin: 7,
      ageBandMax: 11,
      baseEnergyLevel: 9,
      specializedInterests: ["mysteries", "puzzles"],
      preferredSkills: ["comparison"],
    ),
  ];

  @override
  State<CharacterSelectionPage> createState() => _CharacterSelectionPageState();
}

class _CharacterSelectionPageState extends State<CharacterSelectionPage> {
  @override
  void initState() {
    super.initState();
    // Load characters when page initializes
    context.read<CharacterBloc>().add(const CharacterEvent.loadCharacters());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CharacterBloc, CharacterState>(
      listener: (context, state) {
        // Listen for selected state to navigate to chat
        state.whenOrNull(
          selected: (characters, selectedCharacter) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ChatPage(
                  childId: widget.childId,
                  character: selectedCharacter,
                ),
              ),
            );
          },
          error: (message, cachedCharacters) {
            // Show error snackbar
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                backgroundColor: Colors.red,
              ),
            );
          },
        );
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.indigo.shade900, Colors.purple.shade800],
            ),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                const Text(
                  'Choose Your Companion',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Who will join your adventure today?',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 18,
                  ),
                ),
                Expanded(
                  child: BlocBuilder<CharacterBloc, CharacterState>(
                    builder: (context, state) {
                      return state.whenOrNull(
                            initial: () => _buildLoadingState(),
                            loading: () => _buildLoadingState(),
                            loaded: (characters, selectedCharacterId) =>
                                _CharacterList(
                              characters: characters,
                              selectedCharacterId: selectedCharacterId,
                              childId: widget.childId,
                            ),
                            selecting: (characters, characterId) =>
                                _buildSelectingState(characters, characterId),
                            selected: (characters, selectedCharacter) =>
                                _CharacterList(
                              characters: characters,
                              selectedCharacterId: selectedCharacter.id,
                              childId: widget.childId,
                            ),
                            error: (message, cachedCharacters) =>
                                _buildErrorState(
                              message,
                              cachedCharacters,
                            ),
                          ) ??
                          _buildLoadingState();
                    },
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 16),
          Text(
            'Loading your companions...',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectingState(List<Character> characters, String characterId) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.white),
          const SizedBox(height: 16),
          Text(
            'Preparing ${_getCharacterName(characters, characterId)}...',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message, List<Character>? cachedCharacters) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.white, size: 64),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          if (cachedCharacters != null && cachedCharacters.isNotEmpty)
            Column(
              children: [
                const Text(
                  'Using cached characters',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 16),
                _CharacterList(
                  characters: cachedCharacters,
                  selectedCharacterId: null,
                  childId: widget.childId,
                ),
              ],
            )
          else
            ElevatedButton(
              onPressed: () {
                context
                    .read<CharacterBloc>()
                    .add(const CharacterEvent.refreshCharacters());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
              ),
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }

  String _getCharacterName(List<Character> characters, String characterId) {
    try {
      return characters.firstWhere((c) => c.id == characterId).name;
    } catch (e) {
      return 'character';
    }
  }
}

class _CharacterList extends StatefulWidget {
  final List<Character> characters;
  final String? selectedCharacterId;
  final String childId;

  const _CharacterList({
    required this.characters,
    required this.selectedCharacterId,
    required this.childId,
  });

  @override
  State<_CharacterList> createState() => _CharacterListState();
}

class _CharacterListState extends State<_CharacterList> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.8);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.characters.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_off, color: Colors.white, size: 64),
            const SizedBox(height: 16),
            const Text(
              'No characters available',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return PageView.builder(
      controller: _pageController,
      onPageChanged: (int page) {
        setState(() {
          _currentPage = page;
        });
      },
      itemCount: widget.characters.length,
      itemBuilder: (context, index) {
        final character = widget.characters[index];
        final isSelected = _currentPage == index;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          margin: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: isSelected ? 40 : 80,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              const SizedBox(height: 40),
              // Avatar Circle
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.indigo.shade100, width: 4),
                ),
                child: ClipOval(
                  child: Image.network(
                    character.avatarUrl ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.person, size: 80, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                character.name,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  character.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
              ),
              const Spacer(),
              if (isSelected)
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: ElevatedButton(
                    onPressed: () {
                      // Dispatch selectCharacter event
                      context.read<CharacterBloc>().add(
                            CharacterEvent.selectCharacter(
                              childId: widget.childId,
                              characterId: character.id,
                            ),
                          );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 48,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'Let\'s Go!',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
