class CreateRequests < ActiveRecord::Migration[8.0]
  def change
    create_table :requests do |t|
      t.string :request_id, null: false, index: { unique: true }
      t.string :model, null: false, index: true
      t.integer :message_count
      t.integer :prompt_tokens
      t.integer :completion_tokens
      t.integer :total_tokens
      t.integer :duration_ms
      t.string :error_type
      t.text :error_message

      t.timestamps
    end

    add_index :requests, :created_at
    add_index :requests, :error_type
  end
end
