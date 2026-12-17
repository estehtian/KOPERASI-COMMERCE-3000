cooperative_slug = ENV["SEED_COOPERATIVE_SLUG"].to_s
abort "Set SEED_COOPERATIVE_SLUG to an existing cooperative before seeding tenant products." if cooperative_slug.blank?

cooperative = Cooperative.find_by!(slug: cooperative_slug)

TenantDatabaseContext.with(cooperative.id) do
  [
    { name: "Kaos Basic", sku: "FC-KAOS-001", price: 75000, stock: 25, description: "Contoh produk untuk demonstrasi." },
    { name: "Jaket Harian", sku: "FC-JAKET-001", price: 185000, stock: 8, description: "Contoh produk untuk demonstrasi." },
    { name: "Topi Casual", sku: "FC-TOPI-001", price: 55000, stock: 3, description: "Contoh produk stok rendah." }
  ].each do |attributes|
    cooperative.products.find_or_create_by!(sku: attributes[:sku]) do |product|
      product.assign_attributes(attributes)
    end
  end
end
