package mx.edu.tecdesoftware.market_backend_26.domain.repository;
import mx.edu.tecdesoftware.market_backend_26.domain.service.Product;

import java.util.List;
import java.util.Optional;

public interface ProductRepository {
    List<Product> getAll();
    Optional<List<Product>> getByCategory (int categoryId);
    Optional<List<Product>> getByScarceProducts (int quantity);
    Optional<Product> getProduct (int productId);
    Product save(Product product);
    Optional<Product> update(int productId, Product product);
    void delete (int productId);
}
