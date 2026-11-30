package mx.edu.tecdesoftware.market_backend_26.domain.service;

import mx.edu.tecdesoftware.market_backend_26.domain.repository.ProductRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;
import java.util.Optional;

@Service
public class ProductService {
    @Autowired
    private ProductRepository productRepository;

    public List<Product> getAll(){
        return productRepository.getAll();
    }

    public Optional<Product> getProduct(int productId){
        return productRepository.getProduct(productId);
    }

    public Optional<List<Product>> getByCategory(int categoryId){
        return productRepository.getByCategory(categoryId);
    }

    public Product save(Product product){
        //H2.B Todo producto nuevo nace activo
        product.setActive(true);
        return productRepository.save(product);
    }

    //H2.B Actualizar (PUT)
    public Optional<Product> update(int productId, Product product){
        return productRepository.update(productId, product);
    }

    public boolean delete(int productId){
        //Verificar que existe antes de borrar
        if (getProduct(productId).isPresent()){
            productRepository.delete(productId);
            return true;
        }
        return false;
    }
}
