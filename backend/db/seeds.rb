[
  { name: "Kaos Basic", sku: "FC-KAOS-001", price: 75000, stock: 25, description: "Contoh produk untuk demonstrasi." },
  { name: "Jaket Harian", sku: "FC-JAKET-001", price: 185000, stock: 8, description: "Contoh produk untuk demonstrasi." },
  { name: "Topi Casual", sku: "FC-TOPI-001", price: 55000, stock: 3, description: "Contoh produk stok rendah." }
].each do |attributes|
  Product.find_or_create_by!(sku: attributes[:sku]) { |product| product.assign_attributes(attributes) }
end
