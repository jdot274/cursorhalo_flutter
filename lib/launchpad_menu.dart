// launchpad_menu.dart - Flutter cross-platform implementation
// macOS Launchpad-style 3-section launcher
// Phase 1.2 Enhancement: Apps + Features + System sections

import 'package:flutter/material.dart';
import 'dart:ui';

class FeatureItem {
  final String id;
  final String icon;
  final String label;
  final Color color;
  final String description;
  final String? shortcut;

  FeatureItem({
    required this.id,
    required this.icon,
    required this.label,
    required this.color,
    required this.description,
    this.shortcut,
  });
}

class AppItem {
  final String id;
  final String icon;
  final String name;

  AppItem({
    required this.id,
    required this.icon,
    required this.name,
  });
}

class LaunchpadMenu extends StatefulWidget {
  final bool isOpen;
  final List<AppItem> apps;
  final VoidCallback onClose;
  final Function(String) onActionSelect;
  final Function(AppItem) onLaunchApp;

  const LaunchpadMenu({
    super.key,
    required this.isOpen,
    required this.apps,
    required this.onClose,
    required this.onActionSelect,
    required this.onLaunchApp,
  });

  @override
  State<LaunchpadMenu> createState() => _LaunchpadMenuState();
}

class _LaunchpadMenuState extends State<LaunchpadMenu>
    with SingleTickerProviderStateMixin {
  String? hoveredId;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  // Section 2: Features (7 items)
  final List<FeatureItem> featureItems = [
    FeatureItem(
      id: 'designer',
      icon: '🎨',
      label: 'Designer',
      color: const Color(0xFF3B82F6),
      description: 'Create custom widgets',
    ),
    FeatureItem(
      id: 'create',
      icon: '✨',
      label: 'Create',
      color: const Color(0xFF8B5CF6),
      description: 'Build new workflows',
    ),
    FeatureItem(
      id: 'library',
      icon: '📚',
      label: 'Library',
      color: const Color(0xFFEC4899),
      description: 'Browse widget templates',
    ),
    FeatureItem(
      id: 'organize',
      icon: '📊',
      label: 'Organize',
      color: const Color(0xFF10B981),
      description: 'Auto-arrange widgets',
    ),
    FeatureItem(
      id: 'extensions',
      icon: '📦',
      label: 'Extensions',
      color: const Color(0xFFF59E0B),
      description: 'Add new capabilities',
    ),
    FeatureItem(
      id: 'workflows',
      icon: '🔗',
      label: 'Workflows',
      color: const Color(0xFF06B6D4),
      description: 'Manage automations',
    ),
    FeatureItem(
      id: 'inspect',
      icon: '🔍',
      label: 'Inspect',
      color: const Color(0xFF6366F1),
      description: 'Analyze UI elements',
    ),
  ];

  // Section 3: System (3 items)
  final List<FeatureItem> systemItems = [
    FeatureItem(
      id: 'settings',
      icon: '⚙️',
      label: 'Settings',
      color: const Color(0xFF64748B),
      description: 'App configuration',
      shortcut: '⌘,',
    ),
    FeatureItem(
      id: 'help',
      icon: '❓',
      label: 'Help',
      color: const Color(0xFF8B5CF6),
      description: 'Get assistance',
      shortcut: '⌘/',
    ),
    FeatureItem(
      id: 'shortcuts',
      icon: '⌨️',
      label: 'Shortcuts',
      color: const Color(0xFF06B6D4),
      description: 'Keyboard shortcuts',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );

    if (widget.isOpen) {
      _animationController.forward();
    }
  }

  @override
  void didUpdateWidget(LaunchpadMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen && !oldWidget.isOpen) {
      _animationController.forward();
    } else if (!widget.isOpen && oldWidget.isOpen) {
      _animationController.reverse();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isOpen) return const SizedBox.shrink();

    return GestureDetector(
      onTap: widget.onClose,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Container(
            color: Colors.black.withOpacity(0.85 * _opacityAnimation.value),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 20 * _opacityAnimation.value,
                sigmaY: 20 * _opacityAnimation.value,
              ),
              child: Center(
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Opacity(
                    opacity: _opacityAnimation.value,
                    child: GestureDetector(
                      onTap: () {}, // Prevent close on content tap
                      child: SingleChildScrollView(
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 1100),
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Header
                              _buildHeader(),
                              const SizedBox(height: 40),

                              // Section 1: Apps
                              if (widget.apps.isNotEmpty) ...[
                                _SectionContainer(
                                  title: 'Apps',
                                  delay: 0.15,
                                  isVisible: widget.isOpen,
                                  child: _buildAppsGrid(),
                                ),
                                const SizedBox(height: 40),
                              ],

                              // Section 2: Features
                              _SectionContainer(
                                title: 'Features',
                                delay: 0.2,
                                isVisible: widget.isOpen,
                                child: _buildFeaturesGrid(),
                              ),
                              const SizedBox(height: 40),

                              // Section 3: System
                              _SectionContainer(
                                title: 'System',
                                delay: 0.25,
                                isVisible: widget.isOpen,
                                child: _buildSystemGrid(),
                              ),
                              const SizedBox(height: 40),

                              // Footer hint
                              _buildFooter(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          'Quick Launcher',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: [
              Shadow(
                color: const Color(0xFF3B82F6).withOpacity(0.5),
                blurRadius: 20,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Launch apps, access features, and manage settings',
          style: TextStyle(
            fontSize: 15,
            color: Colors.white.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildAppsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: 1.1,
      ),
      itemCount: widget.apps.length,
      itemBuilder: (context, index) {
        final app = widget.apps[index];
        return _AppButton(
          app: app,
          index: index,
          isHovered: hoveredId == app.id,
          onTap: () => widget.onLaunchApp(app),
          onHover: (isHovered) {
            setState(() {
              hoveredId = isHovered ? app.id : null;
            });
          },
        );
      },
    );
  }

  Widget _buildFeaturesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: 0.85,
      ),
      itemCount: featureItems.length,
      itemBuilder: (context, index) {
        final item = featureItems[index];
        return _FeatureButton(
          item: item,
          index: index,
          isHovered: hoveredId == item.id,
          showShortcut: false,
          onTap: () => widget.onActionSelect(item.id),
          onHover: (isHovered) {
            setState(() {
              hoveredId = isHovered ? item.id : null;
            });
          },
        );
      },
    );
  }

  Widget _buildSystemGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: 0.85,
      ),
      itemCount: systemItems.length,
      itemBuilder: (context, index) {
        final item = systemItems[index];
        return _FeatureButton(
          item: item,
          index: index,
          isHovered: hoveredId == item.id,
          showShortcut: true,
          onTap: () => widget.onActionSelect(item.id),
          onHover: (isHovered) {
            setState(() {
              hoveredId = isHovered ? item.id : null;
            });
          },
        );
      },
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Press ',
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withOpacity(0.5),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'ESC',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'monospace',
              color: Colors.white.withOpacity(0.5),
            ),
          ),
        ),
        Text(
          ' to close',
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withOpacity(0.5),
          ),
        ),
      ],
    );
  }
}

// Section Container Component
class _SectionContainer extends StatefulWidget {
  final String title;
  final double delay;
  final bool isVisible;
  final Widget child;

  const _SectionContainer({
    required this.title,
    required this.delay,
    required this.isVisible,
    required this.child,
  });

  @override
  State<_SectionContainer> createState() => _SectionContainerState();
}

class _SectionContainerState extends State<_SectionContainer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, 20),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    if (widget.isVisible) {
      Future.delayed(Duration(milliseconds: (widget.delay * 1000).toInt()), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: _offsetAnimation.value,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: child,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Row(
            children: [
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          widget.child,
        ],
      ),
    );
  }
}

// App Button Component
class _AppButton extends StatefulWidget {
  final AppItem app;
  final int index;
  final bool isHovered;
  final VoidCallback onTap;
  final Function(bool) onHover;

  const _AppButton({
    required this.app,
    required this.index,
    required this.isHovered,
    required this.onTap,
    required this.onHover,
  });

  @override
  State<_AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<_AppButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );
    Future.delayed(Duration(milliseconds: widget.index * 40), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
      child: MouseRegion(
        onEnter: (_) => widget.onHover(true),
        onExit: (_) => widget.onHover(false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              gradient: widget.isHovered
                  ? const LinearGradient(
                      colors: [Color(0x333B82F6), Color(0x4D3B82F6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.05),
                        Colors.white.withOpacity(0.08),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              border: Border.all(
                color: widget.isHovered
                    ? const Color(0xFF3B82F6).withOpacity(0.5)
                    : Colors.white.withOpacity(0.15),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: widget.isHovered
                  ? [
                      BoxShadow(
                        color: const Color(0xFF3B82F6).withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 12),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            transform: Matrix4.identity()
              ..scale(widget.isHovered ? 1.05 : 1.0)
              ..translate(0.0, widget.isHovered ? -4.0 : 0.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(widget.app.icon, style: const TextStyle(fontSize: 40)),
                const SizedBox(height: 10),
                Text(
                  widget.app.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Feature Button Component
class _FeatureButton extends StatefulWidget {
  final FeatureItem item;
  final int index;
  final bool isHovered;
  final bool showShortcut;
  final VoidCallback onTap;
  final Function(bool) onHover;

  const _FeatureButton({
    required this.item,
    required this.index,
    required this.isHovered,
    required this.showShortcut,
    required this.onTap,
    required this.onHover,
  });

  @override
  State<_FeatureButton> createState() => _FeatureButtonState();
}

class _FeatureButtonState extends State<_FeatureButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );
    Future.delayed(Duration(milliseconds: widget.index * 50), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
      child: MouseRegion(
        onEnter: (_) => widget.onHover(true),
        onExit: (_) => widget.onHover(false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  widget.item.color.withOpacity(0.15),
                  widget.item.color.withOpacity(0.25),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: widget.isHovered
                    ? widget.item.color
                    : widget.item.color.withOpacity(0.4),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: widget.isHovered
                  ? [
                      BoxShadow(
                        color: widget.item.color.withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 12),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            transform: Matrix4.identity()
              ..scale(widget.isHovered ? 1.05 : 1.0)
              ..translate(0.0, widget.isHovered ? -4.0 : 0.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon container
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [widget.item.color, widget.item.color.withOpacity(0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: widget.item.color.withOpacity(0.4),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      widget.item.icon,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Label
                Text(
                  widget.item.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),

                // Description
                Text(
                  widget.item.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.6),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                // Shortcut hint
                if (widget.showShortcut && widget.item.shortcut != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.item.shortcut!,
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
