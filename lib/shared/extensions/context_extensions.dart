import 'package:flutter/material.dart';

extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  Size get size => MediaQuery.sizeOf(this);
  bool get isDarkMode => theme.brightness == Brightness.dark;
}
