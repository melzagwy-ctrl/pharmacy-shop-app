import '../../../../core/error/failure.dart';
import '../../domain/entities/product.dart';

sealed class ProductsState {
  const ProductsState();
}

class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

class ProductsEmpty extends ProductsState {
  const ProductsEmpty();
}

class ProductsLoaded extends ProductsState {
  const ProductsLoaded(this.products);

  final List<Product> products;
}

class ProductsError extends ProductsState {
  const ProductsError(this.failure);

  final Failure failure;
}
