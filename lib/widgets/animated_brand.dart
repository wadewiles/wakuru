import 'dart:async';
import 'package:flutter/material.dart';

class AnimatedBrand extends StatefulWidget {
  final double fontSize;
  final double width;

  const AnimatedBrand({
    super.key,
    this.fontSize = 20,
    this.width = 180,
  });

  @override
  State<AnimatedBrand> createState() => _AnimatedBrandState();
}

class _AnimatedBrandState extends State<AnimatedBrand> {
  static const String _fullText = 'WAKURUGENZI';
  static const String _emoji = '🎬' '🍿' '🤩' '😁';
  static const Duration _typingInterval = Duration(milliseconds: 100);
  static const Duration _emojiDisplayDuration = Duration(seconds: 2);
  static const Duration _fullWordDisplayDuration = Duration(seconds: 4);

  String _displayText = _emoji;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _runLoop();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _runLoop() async {
    while (!_isDisposed) {
      setState(() => _displayText = _emoji);
      await Future.delayed(_emojiDisplayDuration);
      if (_isDisposed) break;

      setState(() => _displayText = '');
      for (int i = 0; i < _fullText.length; i++) {
        if (_isDisposed) break;
        await Future.delayed(_typingInterval);
        if (_isDisposed) break;
        setState(() => _displayText = _fullText.substring(0, i + 1));
      }
      if (_isDisposed) break;

      await Future.delayed(_fullWordDisplayDuration);
      if (_isDisposed) break;

      setState(() => _displayText = '');
      await Future.delayed(const Duration(milliseconds: 500));
      if (_isDisposed) break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      child: Text(
        _displayText,
        style: TextStyle(
          color: Colors.blue,
          fontWeight: FontWeight.bold,
          fontSize: widget.fontSize,
          letterSpacing: 1.5,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}