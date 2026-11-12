import '../core/network/api_service.dart';
import '../features/auth/data/datasources/auth_local_data_source.dart';
import '../features/auth/data/datasources/auth_remote_data_source.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/usecases/auth_use_cases.dart';
import '../features/products/data/repositories/static_product_repository.dart';
import '../features/products/domain/usecases/get_products.dart';

class AppDependencies {
  final AuthUseCases auth;
  final GetProducts getProducts;

  AppDependencies._({required this.auth, required this.getProducts});

  factory AppDependencies.create() {
    final api = ApiService();
    return AppDependencies._(
      auth: AuthUseCases(
        AuthRepositoryImpl(
          remote: AuthRemoteDataSource(api),
          local: AuthLocalDataSource(),
        ),
      ),
      getProducts: GetProducts(StaticProductRepository()),
    );
  }
}
