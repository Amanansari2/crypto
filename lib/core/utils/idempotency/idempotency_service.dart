
import 'dart:convert';
import 'dart:math';

import '../../../shared/services/local_storage_service.dart';

class PendingOrderRecord {
  final String idempotencyKey;
  final String accountId;
  final String orderType;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  const PendingOrderRecord({
    required this.idempotencyKey,
    required this.accountId,
    required this.orderType,
    required this.payload,
    required this.createdAt,
  });

  factory PendingOrderRecord.fromJson(Map<String, dynamic> json) {
    return PendingOrderRecord(
      idempotencyKey: json['idempotencyKey'] as String,
      accountId: json['accountId'] as String,
      orderType: json['orderType'] as String,
      payload: Map<String, dynamic>.from(json['payload'] as Map),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idempotencyKey': idempotencyKey,
      'accountId': accountId,
      'orderType': orderType,
      'payload': payload,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }
}

class IdempotencyService {
  final LocalStorageService _localStorage;

  IdempotencyService(this._localStorage);

  /// Returns the existing pending order if its payload matches.
  /// Otherwise creates and persists a new UUID v4 key.
  Future<PendingOrderRecord> getOrCreatePendingOrder({
    required String accountId,
    required String orderType,
    required Map<String, dynamic> payload,
  }) async {
    final normalizedType = orderType.toUpperCase();

    final existingJson = _localStorage.getPendingOrder(
      accountId: accountId,
      orderType: normalizedType,
    );

    if (existingJson != null) {
      final existing = PendingOrderRecord.fromJson(existingJson);

      if (_encodePayload(existing.payload) != _encodePayload(payload)) {
        throw StateError(
          'A different $normalizedType order is still pending. '
              'Resolve the previous order before creating another one.',
        );
      }

      return existing;
    }

    final record = PendingOrderRecord(
      idempotencyKey: _generateUuidV4(),
      accountId: accountId,
      orderType: normalizedType,
      payload: Map<String, dynamic>.from(payload),
      createdAt: DateTime.now().toUtc(),
    );

    await _localStorage.savePendingOrder(
      accountId: accountId,
      orderType: normalizedType,
      order: record.toJson(),
    );

    return record;
  }

  /// Retrieves a previously persisted pending order.
  PendingOrderRecord? getPendingOrder({
    required String accountId,
    required String orderType,
  }) {
    final json = _localStorage.getPendingOrder(
      accountId: accountId,
      orderType: orderType.toUpperCase(),
    );

    if (json == null) return null;

    try {
      return PendingOrderRecord.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  /// Clears a pending order only after its result is known.
  Future<void> completePendingOrder({
    required String accountId,
    required String orderType,
  }) async {
    await _localStorage.clearPendingOrder(
      accountId: accountId,
      orderType: orderType.toUpperCase(),
    );
  }

  String _encodePayload(Map<String, dynamic> payload) {
    return jsonEncode(payload);
  }

  String _generateUuidV4() {
    final random = Random.secure();

    final bytes = List<int>.generate(
      16,
          (_) => random.nextInt(256),
    );

    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();

    return '${hex.substring(0, 8)}-'
        '${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-'
        '${hex.substring(20, 32)}';
  }
}
