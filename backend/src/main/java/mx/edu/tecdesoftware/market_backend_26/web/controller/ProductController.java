package mx.edu.tecdesoftware.market_backend_26.web.controller;

import mx.edu.tecdesoftware.market_backend_26.domain.repository.ProductRepository;
import mx.edu.tecdesoftware.market_backend_26.domain.service.Product;
import mx.edu.tecdesoftware.market_backend_26.domain.service.ProductService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;


@RestController
@CrossOrigin(origins = "*")
@RequestMapping("/products")
public class ProductController {

    @Autowired
    private ProductService productService;
    @Autowired
    private ProductRepository productRepository;

    @GetMapping("")
    public ResponseEntity <List<Product>> getAll(){
        return new ResponseEntity<>(productService.getAll(),HttpStatus. OK);
    }

    @GetMapping("/{id}")
    public ResponseEntity <Product> getProduct(@PathVariable ("id") int productId){
        return productService.getProduct(productId)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/category/{categoryId}")
    public ResponseEntity<List<Product>> getByCategory(@PathVariable("categoryId") int categoryId){
        return productService.getByCategory(categoryId)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping("")
    public ResponseEntity <Product> save(@RequestBody Product product){
        //H2.B 201 Created al dar de alta
        return new ResponseEntity<>(productService.save(product),HttpStatus.CREATED);
    }

    //H2.B Editar producto existente
    @PutMapping("/{id}")
    public ResponseEntity<Product> update(@PathVariable("id") int productId,
                                          @RequestBody Product product){
        return productService.update(productId, product)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity delete(@PathVariable("id")int productId){
        if  (productService.delete(productId)){
            return ResponseEntity.ok().build();
        } else
            return ResponseEntity.notFound().build();
    }
}
