import 'package:flutter/material.dart';
import '../models/avatar.dart';

class FramedAvatar extends StatefulWidget {
  final Avatar avatar;
  final double size;
  final bool showAnimation;

  const FramedAvatar({
    super.key,
    required this.avatar,
    this.size = 60,
    this.showAnimation = true,
  });

  @override
  State<FramedAvatar> createState() => _FramedAvatarState();
}

class _FramedAvatarState extends State<FramedAvatar>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.avatar.rarity == AvatarRarity.legendary && widget.showAnimation) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 2),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final borderWidth = widget.size * 0.05;

    if (_controller != null) {
      return AnimatedBuilder(
        animation: _controller!,
        builder: (context, child) {
          return _buildFrame(borderWidth, animValue: _controller!.value);
        },
      );
    }

    return _buildFrame(borderWidth);
  }

  Widget _buildFrame(double borderWidth, {double animValue = 0}) {
    final avatar = widget.avatar;
    final size = widget.size;

    List<BoxShadow>? glow;

    switch (avatar.rarity) {
      case AvatarRarity.free:
      case AvatarRarity.common:
        break;
      case AvatarRarity.rare:
        glow = [
          BoxShadow(
            color: const Color(0xFF9C27B0).withValues(alpha: 0.4),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ];
        break;
      case AvatarRarity.legendary:
        glow = [
          BoxShadow(
            color: Color.lerp(
              const Color(0xFFFFD700),
              const Color(0xFFFFA000),
              animValue,
            )!.withValues(alpha: 0.5 + animValue * 0.3),
            blurRadius: 8 + animValue * 6,
            spreadRadius: 1 + animValue * 2,
          ),
        ];
        break;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: glow,
      ),
      child: ClipOval(
        child: Transform.scale(
          scale: 1.08,
          child: Image.asset(
            avatar.assetPath,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Icon(
              Icons.person,
              size: size * 0.5,
              color: Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}
