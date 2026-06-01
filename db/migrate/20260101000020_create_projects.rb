class CreateProjects < ActiveRecord::Migration[8.0]
  def change
    create_table :projects do |t|
      t.string  :name, null: false
      t.string  :code
      t.text    :description
      t.integer :status, default: 0, null: false
      t.date    :start_date
      t.date    :end_date
      t.references :owner, foreign_key: { to_table: :users }
      t.references :department, foreign_key: true
      t.timestamps
    end
    add_index :projects, :status
    add_index :projects, :code, unique: true
  end
end
