  class Validation {
    // ==========================================
    // Validate Required String
    // ==========================================

    static String? required(String? value, String fieldName) {
      if (value == null || value.trim().isEmpty) {
        return '$fieldName is required';
      }

      return null;
    }

    // ==========================================
    // Validate Price
    // ==========================================

    static String? price(double? value) {
      if (value == null) {
        return 'Price is required';
      }

      if (value < 0) {
        return 'Price cannot be negative';
      }

      return null;
    }

    // ==========================================
    // Validate Stock
    // ==========================================

    static String? stock(int? value) {
      if (value == null) {
        return 'Stock is required';
      }

      if (value < 0) {
        return 'Stock cannot be negative';
      }

      return null;
    }
  }