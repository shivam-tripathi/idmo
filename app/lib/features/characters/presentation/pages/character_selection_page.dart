import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/character.dart';
import '../bloc/character_bloc.dart';
import '../bloc/character_event.dart';
import '../bloc/character_state.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/widgets/bouncy_tap.dart';
import '../../../../core/theme/brand_theme.dart';

class CharacterSelectionPage extends StatefulWidget {
  final String childId;
  final String? trackId;

  const CharacterSelectionPage({
    super.key,
    required this.childId,
    this.trackId,
  });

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
            context.pushReplacement(
              AppRouter.chat,
              extra: {
                'character': selectedCharacter,
                'childId': widget.childId,
                if (widget.trackId != null) 'trackId': widget.trackId,
              },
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
          child: Stack(
            children: [
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 50),
                    const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.yellowAccent,
                      size: 40,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Pick Your Friend!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Who should we play with today?',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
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
              Positioned(
                top: 40,
                left: 16,
                child: SafeArea(
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 28),
                    onPressed: () => context.go(AppRouter.trackSelection),
                  ),
                ),
              ),
            ],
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
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutBack,
          margin: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: isSelected ? 20 : 60,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isSelected ? 0.4 : 0.2),
                blurRadius: isSelected ? 30 : 15,
                offset: Offset(0, isSelected ? 15 : 8),
              ),
            ],
          ),
          child: BouncyTap(
            onTap: isSelected ? null : () {
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutBack,
              );
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SizedBox(
                  height: constraints.maxHeight,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      const SizedBox(height: 20),
                      // Avatar Circle with smooth feeling
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0.8, end: 1.0),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: isSelected ? value : 0.9,
                            child: Container(
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.indigo.shade100, 
                                  width: 6,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.indigo.withOpacity(0.1),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: (character.avatarUrl != null && character.avatarUrl!.isNotEmpty)
                                  ? Image.network(
                                      character.avatarUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) =>
                                          const Icon(Icons.person, size: 70, color: Colors.grey),
                                    )
                                  : const Icon(Icons.person, size: 70, color: Colors.grey),
                              ),
                            ),
                          );
                        },
                      ),
                      Text(
                        character.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                          letterSpacing: 1.1,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          character.description,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade700,
                            height: 1.2,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0.0, end: 1.0),
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) {
                              return Transform.scale(
                                scale: value,
                                child: BouncyTap(
                                  onTap: () {
                                    context.read<CharacterBloc>().add(
                                          CharacterEvent.selectCharacter(
                                            childId: widget.childId,
                                            characterId: character.id,
                                          ),
                                        );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 48,
                                      vertical: 18,
                                    ),
                                    decoration: BoxDecoration(
                                      color: BrandTheme.primaryPurple,
                                      borderRadius: BorderRadius.circular(30),
                                      boxShadow: [
                                        BoxShadow(
                                          color: BrandTheme.primaryPurple.withOpacity(0.4),
                                          blurRadius: 15,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: const Text(
                                      'LET\'S GO!',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22, 
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 2.0,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
