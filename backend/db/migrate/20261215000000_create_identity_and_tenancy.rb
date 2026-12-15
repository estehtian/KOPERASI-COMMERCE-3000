class CreateIdentityAndTenancy < ActiveRecord::Migration[7.2]
  def change
    create_table :cooperatives do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.string :status, null: false, default: "active"
      t.timestamps
    end
    add_index :cooperatives, :slug, unique: true

    create_table :users do |t|
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :full_name, null: false
      t.string :status, null: false, default: "active"
      t.datetime :last_sign_in_at
      t.timestamps
    end
    add_index :users, "LOWER(email)", unique: true, name: "index_users_on_lower_email"

    create_table :memberships do |t|
      t.references :user, null: false, foreign_key: true
      t.references :cooperative, null: false, foreign_key: true
      t.string :role, null: false, default: "staff"
      t.string :status, null: false, default: "active"
      t.timestamps
    end
    add_index :memberships, [:user_id, :cooperative_id], unique: true
    add_index :memberships, [:cooperative_id, :role]

    create_table :api_sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :token_digest, null: false
      t.datetime :expires_at, null: false
      t.datetime :revoked_at
      t.string :user_agent
      t.string :ip_address
      t.timestamps
    end
    add_index :api_sessions, :token_digest, unique: true
    add_index :api_sessions, [:user_id, :expires_at]
    
    add_reference :products, :cooperative, null: true, foreign_key: true
    remove_index :products, :sku
    add_index :products, [:cooperative_id, :sku], unique: true
  end
end
