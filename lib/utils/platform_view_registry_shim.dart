// platform_view_registry_shim.dart

// This class acts as a bridge to satisfy the compiler
class platformViewRegistry {
  static void registerViewFactory(String viewId, dynamic Function(int) cb) {
    // This will be overridden by the web implementation
  }
}