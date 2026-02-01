import 'package:flutter/material.dart';
import '../../domain/entities/character.dart';
import '../../../conversation/presentation/pages/chat_page.dart';

class CharacterSelectionPage extends StatelessWidget {
  final String childId;

  const CharacterSelectionPage({super.key, required this.childId});

  // Mock data for demo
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
      greetingMessage: "Meow! I'm Luna. What beautiful things shall we find today?",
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
  Widget build(BuildContext context) {
    return Scaffold(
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
              const Expanded(
                child: CharacterList(characters: mockCharacters),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class CharacterList extends StatefulWidget {
  final List<Character> characters;

  const CharacterList({super.key, required this.characters});

  @override
  State<CharacterList> createState() => _CharacterListState();
}

class _CharacterListState extends State<CharacterList> {
  final PageController _pageController = PageController(viewportFraction: 0.8);
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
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
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatPage(
                            childId: 'demo_child_001',
                            characterId: character.id,
                          ),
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
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
