// lib/utils/user_session.dart
import 'package:flutter/material.dart';

ValueNotifier<Map<String, dynamic>?> currentUser = ValueNotifier(null);

/// Cerrar sesión
void logoutUser() {
  currentUser.value = null;
}
  