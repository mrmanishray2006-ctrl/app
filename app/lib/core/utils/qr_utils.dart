import 'dart:convert';
import 'package:smart_qr_billing/core/config/app_config.dart';

/// Utilities for encoding/decoding QR code values.
class QrUtils {
  QrUtils._();

  /// Create a QR value string from product data.
  /// Format: Base64-encoded JSON with version, storeId, productId, sku.
  static String encodeQrValue({
    required String storeId,
    required String productId,
    required String sku,
  }) {
    final data = {
      'v': AppConfig.qrVersion,
      'sid': storeId,
      'pid': productId,
      'sku': sku,
    };
    return base64Url.encode(utf8.encode(jsonEncode(data)));
  }

  /// Decode a QR value string back to a map.
  /// Returns null if the QR code is invalid.
  static Map<String, dynamic>? decodeQrValue(String encoded) {
    try {
      final decoded = utf8.decode(base64Url.decode(encoded));
      final data = jsonDecode(decoded) as Map<String, dynamic>;

      // Validate required fields
      if (!data.containsKey('v') ||
          !data.containsKey('sid') ||
          !data.containsKey('pid')) {
        return null;
      }

      return data;
    } catch (e) {
      return null;
    }
  }

  /// Extract product ID from a QR value.
  static String? extractProductId(String encoded) {
    final data = decodeQrValue(encoded);
    return data?['pid'] as String?;
  }

  /// Extract store ID from a QR value.
  static String? extractStoreId(String encoded) {
    final data = decodeQrValue(encoded);
    return data?['sid'] as String?;
  }

  /// Validate if a QR code string is a valid Smart QR Billing code.
  static bool isValidQr(String encoded) {
    final data = decodeQrValue(encoded);
    return data != null && data['v'] == AppConfig.qrVersion;
  }
}
