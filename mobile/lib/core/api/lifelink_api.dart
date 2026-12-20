/// Minimal fake client mapped to `docs/openapi.yaml` operation IDs and paths.
/// Replace with a generated transport client when the contract grows in feature
/// phases; keep this adapter as the deterministic test fake.
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class LifeLinkApi {
  Future<HealthResponse> getHealth();
  Future<PublicSummary> getPublicSummary();
}

class HealthResponse {
  const HealthResponse({required this.status, this.requestId});
  final String status;
  final String? requestId;
}

class PublicSummary {
  const PublicSummary({
    required this.sampleData,
    this.registeredDonors,
    this.coordinatedRequests,
    this.partnerBanks,
  });
  factory PublicSummary.fromJson(Map<String, Object?> json) {
    final counts = json['counts'] as Map<String, Object?>? ?? const {};
    return PublicSummary(
      sampleData: json['sampleData'] as bool? ?? false,
      registeredDonors: counts['registeredDonors'] as int?,
      coordinatedRequests: counts['coordinatedRequests'] as int?,
      partnerBanks: counts['partnerBanks'] as int?,
    );
  }
  final bool sampleData;
  final int? registeredDonors;
  final int? coordinatedRequests;
  final int? partnerBanks;
}

class OpenApiMockTransport {
  const OpenApiMockTransport();

  Future<Map<String, Object?>> get(String path) async => switch (path) {
    '/health' => const {'status': 'ok', 'requestId': 'mock-f0'},
    '/public/summary' => const {
      'sampleData': true,
      'counts': {
        'registeredDonors': null,
        'coordinatedRequests': null,
        'partnerBanks': null,
      },
    },
    _ => throw StateError('No F0 OpenAPI mock route for $path'),
  };
}

class MockLifeLinkApi implements LifeLinkApi {
  const MockLifeLinkApi({this.transport = const OpenApiMockTransport()});
  final OpenApiMockTransport transport;

  @override
  Future<HealthResponse> getHealth() async {
    final response = await transport.get('/health');
    return HealthResponse(
      status: response['status']! as String,
      requestId: response['requestId'] as String?,
    );
  }

  @override
  Future<PublicSummary> getPublicSummary() async =>
      PublicSummary.fromJson(await transport.get('/public/summary'));
}

/// Real Supabase adapter. Failures are surfaced to the UI rather than replaced
/// with synthetic values in Live mode.
class SupabaseLifeLinkApi implements LifeLinkApi {
  const SupabaseLifeLinkApi(this.client);

  final SupabaseClient client;

  @override
  Future<HealthResponse> getHealth() async {
    final response = await client.functions.invoke('health');
    final data = response.data;
    if (data is! Map) throw const FormatException('Invalid health response');
    return HealthResponse(
      status: data['status'] as String? ?? 'unavailable',
      requestId: data['requestId'] as String?,
    );
  }

  @override
  Future<PublicSummary> getPublicSummary() async {
    final response = await client.rpc('public_summary');
    if (response is! Map) throw const FormatException('Invalid summary response');
    return PublicSummary.fromJson(Map<String, Object?>.from(response));
  }
}
