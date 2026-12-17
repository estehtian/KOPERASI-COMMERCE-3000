class EnableProductsRowLevelSecurity < ActiveRecord::Migration[7.2]
  def up
    execute "ALTER TABLE products ENABLE ROW LEVEL SECURITY"
    execute "ALTER TABLE products FORCE ROW LEVEL SECURITY"
    execute <<~SQL
      CREATE POLICY products_cooperative_isolation ON products
      USING (
        cooperative_id = NULLIF(current_setting('app.current_cooperative_id', true), '')::bigint
      )
      WITH CHECK (
        cooperative_id = NULLIF(current_setting('app.current_cooperative_id', true), '')::bigint
      )
    SQL
  end

  def down
    execute "DROP POLICY products_cooperative_isolation ON products"
    execute "ALTER TABLE products NO FORCE ROW LEVEL SECURITY"
    execute "ALTER TABLE products DISABLE ROW LEVEL SECURITY"
  end
end
