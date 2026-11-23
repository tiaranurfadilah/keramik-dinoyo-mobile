import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:keramik_dinoyo_mobile/core/network/api_client.dart';
import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/repositories/catalog_repository.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/viewmodels/explore_viewmodel.dart';

class _FakeApiClient extends ApiClient {
  _FakeApiClient({this.failPage}) : super(client: http.Client());

  final int? failPage;
  int? requestedPage;
  int? requestedLimit;

  @override
  Future<Object?> get(
    String path, {
    Map<String, Object?> queryParameters = const {},
  }) async {
    if (path == '/categories') {
      return {'success': true, 'data': []};
    }
    if (path == '/shops') {
      return {
        'success': true,
        'data': [
          {
            'id': 5,
            'name': 'Studio Dinoyo',
            'description': 'Pengrajin keramik lokal.',
            'image': null,
            'whatsapp': '08123456789',
            'address': 'Jl. Dinoyo, Malang',
            'is_active': true,
          },
        ],
      };
    }

    requestedPage = queryParameters['page'] as int?;
    requestedLimit = queryParameters['limit'] as int?;
    if (requestedPage == failPage) {
      throw const ApiException('Server tidak dapat dijangkau.');
    }

    return {
      'success': true,
      'data': [
        {
          'id': requestedPage,
          'name': 'Produk halaman $requestedPage',
          'price': 10000,
          'stock': 2,
          'image': null,
          'shop': {'name': 'Studio Dinoyo'},
          'category': {'name': 'Keramik'},
        },
      ],
      'pagination': {
        'total': 507,
        'page': requestedPage,
        'limit': requestedLimit,
        'totalPages': 26,
      },
    };
  }
}

void main() {
  test('requests 20 products and clamps navigation to the last page', () async {
    final api = _FakeApiClient();
    final viewModel = ExploreViewModel(
      CatalogRepository(apiClient: api),
    );
    addTearDown(viewModel.dispose);

    await viewModel.loadInitial();
    expect(api.requestedPage, 1);
    expect(api.requestedLimit, 20);
    expect(viewModel.visibleProducts, hasLength(1));
    expect(viewModel.visibleStudios.single.id, '5');
    expect(viewModel.visibleStudios.single.phone, '08123456789');

    await viewModel.goToPage(2);
    expect(api.requestedPage, 2);
    expect(viewModel.page, 2);

    await viewModel.goToPage(999);
    expect(api.requestedPage, 26);
    expect(viewModel.page, 26);
  });

  test('does not retain the previous page after a failed request', () async {
    final api = _FakeApiClient(failPage: 2);
    final viewModel = ExploreViewModel(
      CatalogRepository(apiClient: api),
    );
    addTearDown(viewModel.dispose);

    await viewModel.loadProducts();
    expect(viewModel.visibleProducts, hasLength(1));

    await viewModel.goToPage(2);
    expect(viewModel.visibleProducts, isEmpty);
    expect(viewModel.error, 'Server tidak dapat dijangkau.');
  });
}
