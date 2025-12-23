// horizontal_bar.dart - Flutter cross-platform implementation
// Bottom horizontal bar with Hub icon, Category pills, and Search
// Similar to macOS Touch Bar or iOS bottom navigation

import 'package:flutter/material.dart';
import 'dart:ui';

class Category {
  final String id;
  final String name;
  final String icon;
  final String folder;

  Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.folder,
  });
}

class HorizontalBar extends StatefulWidget {
  final VoidCallback onOpenControlCenter;
  final VoidCallback onOpenStudio;
  final VoidCallback onSearch;

  const HorizontalBar({
    super.key,
    required this.onOpenControlCenter,
    required this.onOpenStudio,
    required this.onSearch,
  });

  @override
  State<HorizontalBar> createState() => _HorizontalBarState();
}

class _HorizontalBarState extends State<HorizontalBar>
    with SingleTickerProviderStateMixin {
  Category? activeCategory;
  Category? hoveredCategory;
  String? hoveredButton;

  late AnimationController _animationController;
  late Animation<double> _slideAnimation;

  final List<Category> categories = [
    Category(id: 'social', name: 'Social', icon: '📱', folder: 'Social'),
    Category(id: 'work', name: 'Work', icon: '💼', folder: 'Work'),
    Category(id: 'creative', name: 'Creative', icon: '🎨', folder: 'Creative'),
    Category(
        id: 'productivity',
        name: 'Productivity',
        icon: '⚡',
        folder: 'Productivity'),
    Category(id: 'dev', name: 'Dev', icon: '👨‍💻', folder: 'Dev'),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _slideAnimation = Tween<double>(begin: 60, end: 0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void toggleCategory(Category category) {
    setState(() {
      if (activeCategory?.id == category.id) {
        activeCategory = null;
      } else {
        activeCategory = category;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _slideAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: child,
        );
      },
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E23).withOpacity(0.95),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    // Hub Icon - Opens Control Center
                    _HubButton(
                      isHovered: hoveredButton == 'hub',
                      onTap: widget.onOpenControlCenter,
                      onHover: (isHovered) {
                        setState(() {
                          hoveredButton = isHovered ? 'hub' : null;
                        });
                      },
                    ),

                    const SizedBox(width: 12),

                    // Divider
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.white.withOpacity(0.1),
                    ),

                    const SizedBox(width: 12),

                    // Category Pills
                    ...categories.map((category) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _CategoryPill(
                            category: category,
                            isActive: activeCategory?.id == category.id,
                            isHovered: hoveredCategory?.id == category.id,
                            onTap: () => toggleCategory(category),
                            onHover: (isHovered) {
                              setState(() {
                                hoveredCategory = isHovered ? category : null;
                              });
                            },
                          ),
                        )),

                    const SizedBox(width: 4),

                    // Divider
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.white.withOpacity(0.1),
                    ),

                    const SizedBox(width: 12),

                    // Studio Button
                    _StudioButton(
                      isHovered: hoveredButton == 'studio',
                      onTap: widget.onOpenStudio,
                      onHover: (isHovered) {
                        setState(() {
                          hoveredButton = isHovered ? 'studio' : null;
                        });
                      },
                    ),

                    const SizedBox(width: 12),

                    // Search Button
                    _SearchButton(
                      isHovered: hoveredButton == 'search',
                      onTap: widget.onSearch,
                      onHover: (isHovered) {
                        setState(() {
                          hoveredButton = isHovered ? 'search' : null;
                        });
                      },
                    ),
                  ],
                ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Hub Button Component
class _HubButton extends StatelessWidget {
  final bool isHovered;
  final VoidCallback onTap;
  final Function(bool) onHover;

  const _HubButton({
    required this.isHovered,
    required this.onTap,
    required this.onHover,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: isHovered
                ? [
                    BoxShadow(
                      color: const Color(0xFF3B82F6).withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [],
          ),
          transform: Matrix4.identity()..scale(isHovered ? 1.1 : 1.0),
          child: const Center(
            child: Text(
              '⚡',
              style: TextStyle(fontSize: 20),
            ),
          ),
        ),
      ),
    );
  }
}

// Category Pill Component
class _CategoryPill extends StatelessWidget {
  final Category category;
  final bool isActive;
  final bool isHovered;
  final VoidCallback onTap;
  final Function(bool) onHover;

  const _CategoryPill({
    required this.category,
    required this.isActive,
    required this.isHovered,
    required this.onTap,
    required this.onHover,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isActive
                ? const Color(0xFF3B82F6).withOpacity(0.2)
                : Colors.white.withOpacity(isHovered ? 0.1 : 0.05),
            border: Border.all(
              color: isActive
                  ? const Color(0xFF3B82F6).withOpacity(0.4)
                  : Colors.white.withOpacity(isHovered ? 0.15 : 0.08),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                category.icon,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(width: 6),
              Text(
                category.name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isActive
                      ? Colors.white
                      : Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Studio Button Component
class _StudioButton extends StatelessWidget {
  final bool isHovered;
  final VoidCallback onTap;
  final Function(bool) onHover;

  const _StudioButton({
    required this.isHovered,
    required this.onTap,
    required this.onHover,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF8B5CF6).withOpacity(isHovered ? 0.25 : 0.15),
                const Color(0xFF3B82F6).withOpacity(isHovered ? 0.25 : 0.15),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: const Color(0xFF8B5CF6).withOpacity(isHovered ? 0.5 : 0.3),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF8B5CF6)
                    .withOpacity(isHovered ? 0.35 : 0.2),
                blurRadius: isHovered ? 16 : 8,
                offset: Offset(0, isHovered ? 4 : 2),
              ),
            ],
          ),
          transform: Matrix4.identity()
            ..translate(0.0, isHovered ? -2.0 : 0.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🛠️', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              const Text(
                'Studio',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '⌘⇧U',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Search Button Component
class _SearchButton extends StatelessWidget {
  final bool isHovered;
  final VoidCallback onTap;
  final Function(bool) onHover;

  const _SearchButton({
    required this.isHovered,
    required this.onTap,
    required this.onHover,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(isHovered ? 0.1 : 0.05),
            border: Border.all(
              color: Colors.white.withOpacity(isHovered ? 0.15 : 0.08),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🔍', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Text(
                '⌘K',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
