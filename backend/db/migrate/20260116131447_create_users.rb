class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :username
      t.string :password_digest
      t.string :telegram_username
      t.bigint :telegram_id
      t.string :auth_code
      t.boolean :is_verified, default: false

      t.timestamps
    end
  end
end
