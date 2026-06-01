class CreateLeaveTables < ActiveRecord::Migration[8.0]
  def change
    create_table :leave_types do |t|
      t.string  :name, null: false
      t.integer :default_balance_days, default: 0, null: false
      t.boolean :paid, default: true, null: false
      t.timestamps
    end
    add_index :leave_types, :name, unique: true

    create_table :leave_balances do |t|
      t.references :user, null: false, foreign_key: true
      t.references :leave_type, null: false, foreign_key: true
      t.decimal :balance_days, precision: 6, scale: 2, default: 0, null: false
      t.integer :year, null: false
      t.timestamps
    end
    add_index :leave_balances, %i[user_id leave_type_id year], unique: true, name: "idx_leave_balance_unique"

    create_table :leave_requests do |t|
      t.references :user, null: false, foreign_key: true
      t.references :leave_type, null: false, foreign_key: true
      t.date    :start_date, null: false
      t.date    :end_date,   null: false
      t.decimal :days, precision: 6, scale: 2, null: false
      t.integer :status, default: 0, null: false
      t.text    :reason
      t.text    :reviewer_notes
      t.references :reviewer, foreign_key: { to_table: :users }
      t.datetime :reviewed_at
      t.timestamps
    end
    add_index :leave_requests, :status

    create_table :holidays do |t|
      t.string :name, null: false
      t.date   :date, null: false
      t.boolean :recurring, default: false, null: false
      t.timestamps
    end
    add_index :holidays, :date, unique: true
  end
end
